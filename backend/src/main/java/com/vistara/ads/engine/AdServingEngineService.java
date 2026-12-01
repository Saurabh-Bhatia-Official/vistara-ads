package com.vistara.ads.engine;

import com.vistara.ads.advertiser.*;
import com.vistara.ads.publisher.*;
import com.vistara.ads.tracking.AdRequest;
import com.vistara.ads.tracking.AdRequestRepository;
import com.vistara.ads.tracking.TrackingTokenService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

@Service
public class AdServingEngineService {

    private final PlacementRepository placementRepository;
    private final PropertyRepository propertyRepository;
    private final CampaignRepository campaignRepository;
    private final CreativeRepository creativeRepository;
    private final AdvertiserRepository advertiserRepository;
    private final AdRequestRepository adRequestRepository;
    private final TrackingTokenService tokenService;
    private final ConcurrentHashMap<String, AtomicInteger> placementRotationIndex = new ConcurrentHashMap<>();

    public AdServingEngineService(
            PlacementRepository placementRepository,
            PropertyRepository propertyRepository,
            CampaignRepository campaignRepository,
            CreativeRepository creativeRepository,
            AdvertiserRepository advertiserRepository,
            AdRequestRepository adRequestRepository,
            TrackingTokenService tokenService) {
        this.placementRepository = placementRepository;
        this.propertyRepository = propertyRepository;
        this.campaignRepository = campaignRepository;
        this.creativeRepository = creativeRepository;
        this.advertiserRepository = advertiserRepository;
        this.adRequestRepository = adRequestRepository;
        this.tokenService = tokenService;
    }

    @Transactional
    public AdServeDTOs.AdResponseDto serveAd(AdServeDTOs.AdRequestDto req, String clientIp, String userAgent, String baseUrl) {
        String requestId = "req_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);

        Placement placement = placementRepository.findById(req.getPlacementId()).orElse(null);
        if (placement == null || !"ACTIVE".equals(placement.getStatus())) {
            recordAdRequest(requestId, req.getPlacementId(), clientIp, userAgent, req.getCountry(), req.getDevice(), false);
            return AdServeDTOs.AdResponseDto.noFill(requestId, req.getPlacementId());
        }

        // Domain verification check (PRD Section 13 & 15)
        Property property = propertyRepository.findById(placement.getPropertyId()).orElse(null);
        if (property == null || !"VERIFIED".equals(property.getVerificationStatus())) {
            recordAdRequest(requestId, placement.getId(), clientIp, userAgent, req.getCountry(), req.getDevice(), false);
            return AdServeDTOs.AdResponseDto.noFill(requestId, placement.getId());
        }

        // Find active campaigns
        List<Campaign> activeCampaigns = campaignRepository.findByStatus("ACTIVE");
        List<Candidate> candidates = new ArrayList<>();

        for (Campaign campaign : activeCampaigns) {
            // Check budget & balance
            Advertiser adv = advertiserRepository.findById(campaign.getAdvertiserId()).orElse(null);
            if (adv == null || adv.getBalanceMicros() < campaign.getBidMicros()) {
                continue;
            }
            if (campaign.getSpentMicros() >= campaign.getTotalBudgetMicros()) {
                continue;
            }

            // Target filtering
            if (campaign.getTargetCountry() != null && req.getCountry() != null &&
                    !campaign.getTargetCountry().equalsIgnoreCase(req.getCountry())) {
                continue;
            }
            if (campaign.getTargetDevice() != null && req.getDevice() != null &&
                    !campaign.getTargetDevice().equalsIgnoreCase(req.getDevice())) {
                continue;
            }

            // Find matching creatives
            List<Creative> creatives = creativeRepository.findByCampaignIdAndStatusIn(campaign.getId(), List.of("APPROVED", "ACTIVE"));
            for (Creative creative : creatives) {
                // Size matching or format matching
                boolean exactSizeMatch = (creative.getWidth() == placement.getWidth() && creative.getHeight() == placement.getHeight());
                boolean flexibleSize = (creative.getWidth() == 0 || placement.getWidth() == 0);
                boolean formatMatch = creative.getFormat().equalsIgnoreCase(placement.getFormat());

                boolean isRichFormat = "NATIVE".equalsIgnoreCase(placement.getFormat())
                        || "VIDEO".equalsIgnoreCase(placement.getFormat())
                        || "INTERSTITIAL".equalsIgnoreCase(placement.getFormat());

                if (!isRichFormat && !exactSizeMatch && !flexibleSize) {
                    continue;
                }
                if (isRichFormat && !formatMatch) {
                    continue;
                }

                // eCPM calculation (PRD Section 12)
                long ecpmMicros;
                if ("CPM".equalsIgnoreCase(campaign.getPricingModel())) {
                    ecpmMicros = campaign.getBidMicros();
                } else {
                    // CPC eCPM = bid * predictedCTR (2%) * 1000
                    ecpmMicros = (long) (campaign.getBidMicros() * 0.02 * 1000);
                }

                if (ecpmMicros >= placement.getFloorCpmMicros()) {
                    candidates.add(new Candidate(campaign, creative, ecpmMicros));
                }
            }
        }

        if (candidates.isEmpty()) {
            recordAdRequest(requestId, placement.getId(), clientIp, userAgent, req.getCountry(), req.getDevice(), false);
            return AdServeDTOs.AdResponseDto.noFill(requestId, placement.getId());
        }

        // Winner selection: First-price auction with fair rotation across top-bidding creatives
        candidates.sort((a, b) -> Long.compare(b.ecpmMicros, a.ecpmMicros));
        long topEcpm = candidates.get(0).ecpmMicros;
        List<Candidate> topCandidates = candidates.stream()
                .filter(c -> c.ecpmMicros >= topEcpm)
                .toList();

        // Round-robin rotation among competitive creatives so ads auto-change smoothly
        int rotIdx = Math.abs(placementRotationIndex.computeIfAbsent(placement.getId(), k -> new AtomicInteger(0)).getAndIncrement()) % topCandidates.size();
        Candidate winner = topCandidates.get(rotIdx);

        // Generate signed tokens
        String token = tokenService.generateToken(
                requestId,
                placement.getId(),
                winner.campaign.getId(),
                winner.creative.getId(),
                winner.campaign.getBidMicros(),
                winner.campaign.getPricingModel()
        );

        String host = (baseUrl != null && !baseUrl.isBlank()) ? baseUrl : "http://localhost:8088";
        String impressionUrl = host + "/t/i/" + token;
        String clickUrl = host + "/t/c/" + token;
        long expiry = System.currentTimeMillis() + (1800 * 1000L);

        String titleText = winner.creative.getTitle() != null ? winner.creative.getTitle() : "Sponsored Ad";
        String descText = winner.creative.getDescription() != null ? winner.creative.getDescription() : "Click to explore now.";
        String imgUrl = winner.creative.getImageUrl();

        String html;
        int pw = placement.getWidth();
        int ph = placement.getHeight();
        String fmt = winner.creative.getFormat() != null ? winner.creative.getFormat() : placement.getFormat();

        // 1. NATIVE In-Feed Content Format
        if ("NATIVE".equalsIgnoreCase(fmt)) {
            html = "<div style=\"width:100%;height:100%;box-sizing:border-box;border:1px solid #e2e8f0;background:#ffffff;border-radius:8px;padding:12px 16px;font-family:system-ui,-apple-system,sans-serif;display:flex;align-items:center;gap:16px;overflow:hidden;\">" +
                    "  <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"text-decoration:none;color:inherit;display:flex;align-items:center;width:100%;height:100%;gap:16px;\">" +
                    "    <img src=\"" + imgUrl + "\" alt=\"" + titleText + "\" onerror=\"this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\\'http://www.w3.org/2000/svg\\' width=\\'130\\' height=\\'95\\' viewBox=\\'0 0 130 95\\'><rect fill=\\'%232563eb\\' width=\\'130\\' height=\\'95\\'/><text fill=\\'%23ffffff\\' font-family=\\'sans-serif\\' font-size=\\'12\\' font-weight=\\'bold\\' x=\\'50%25\\' y=\\'50%25\\' dominant-baseline=\\'middle\\' text-anchor=\\'middle\\'>SPONSORED</text></svg>';\" style=\"width:130px;height:95px;object-fit:cover;border-radius:6px;flex-shrink:0;\"/>" +
                    "    <div style=\"flex:1;min-width:0;\">" +
                    "      <div style=\"font-size:11px;font-weight:700;color:#2563eb;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:4px;\">Promoted • Sponsored Story</div>" +
                    "      <div style=\"font-size:15px;font-weight:bold;color:#0f172a;line-height:1.3;margin-bottom:6px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;\">" + titleText + "</div>" +
                    "      <div style=\"font-size:12px;color:#64748b;line-height:1.4;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;\">" + descText + "</div>" +
                    "    </div>" +
                    "    <div style=\"display:flex;flex-direction:column;align-items:flex-end;gap:6px;flex-shrink:0;\">" +
                    "      <span style=\"background:#0f172a;color:#ffffff;font-size:11px;font-weight:600;padding:6px 12px;border-radius:6px;\">Read Story</span>" +
                    "      <span style=\"font-size:9px;color:#94a3b8;\">Ads by Vistara</span>" +
                    "    </div>" +
                    "  </a>" +
                    "</div>";
        }
        // 2. VIDEO Format
        else if ("VIDEO".equalsIgnoreCase(fmt)) {
            html = "<div style=\"width:100%;height:100%;box-sizing:border-box;border:1px solid #1e293b;background:#0f172a;border-radius:8px;position:relative;overflow:hidden;font-family:system-ui,-apple-system,sans-serif;color:#ffffff;\">" +
                    "  <div style=\"position:relative;width:100%;height:100%;display:flex;flex-direction:column;\">" +
                    "    <div style=\"position:relative;flex:1;background:#000;display:flex;align-items:center;justify-content:center;overflow:hidden;\">" +
                    "      <img src=\"" + imgUrl + "\" alt=\"" + titleText + "\" onerror=\"this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\\'http://www.w3.org/2000/svg\\' width=\\'480\\' height=\\'210\\' viewBox=\\'0 0 480 210\\'><rect fill=\\'%230f172a\\' width=\\'480\\' height=\\'210\\'/><text fill=\\'%2338bdf8\\' font-family=\\'sans-serif\\' font-size=\\'18\\' font-weight=\\'bold\\' x=\\'50%25\\' y=\\'50%25\\' dominant-baseline=\\'middle\\' text-anchor=\\'middle\\'>Apex Velocity 2026</text></svg>';\" style=\"width:100%;height:100%;object-fit:cover;opacity:0.85;\"/>" +
                    "      <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"position:absolute;display:flex;align-items:center;justify-content:center;width:52px;height:52px;background:rgba(37,99,235,0.9);border-radius:50%;color:white;text-decoration:none;box-shadow:0 4px 12px rgba(0,0,0,0.4);\">" +
                    "        <svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"currentColor\"><path d=\"M8 5v14l11-7z\"/></svg>" +
                    "      </a>" +
                    "      <span style=\"position:absolute;top:10px;left:10px;background:rgba(0,0,0,0.7);padding:2px 8px;border-radius:4px;font-size:10px;font-weight:bold;color:#f8fafc;\">Video Ad • 0:15</span>" +
                    "    </div>" +
                    "    <div style=\"padding:8px 14px;background:#1e293b;display:flex;justify-content:space-between;align-items:center;\">" +
                    "      <div style=\"min-width:0;flex:1;\">" +
                    "        <div style=\"font-size:13px;font-weight:bold;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;\">" + titleText + "</div>" +
                    "        <div style=\"font-size:10px;color:#94a3b8;\">Sponsored Video • Ads by Vistara</div>" +
                    "      </div>" +
                    "      <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"background:#2563eb;color:#ffffff;text-decoration:none;font-size:11px;font-weight:bold;padding:5px 12px;border-radius:4px;flex-shrink:0;\">Learn More</a>" +
                    "    </div>" +
                    "  </div>" +
                    "</div>";
        }
        // 3. INTERSTITIAL Format
        else if ("INTERSTITIAL".equalsIgnoreCase(fmt)) {
            html = "<div style=\"width:100%;height:100%;box-sizing:border-box;border:2px solid #2563eb;background:#0f172a;color:#ffffff;border-radius:12px;overflow:hidden;font-family:system-ui,-apple-system,sans-serif;display:flex;flex-direction:column;position:relative;\">" +
                    "  <div style=\"height:52%;position:relative;background:#000;\">" +
                    "    <img src=\"" + imgUrl + "\" alt=\"" + titleText + "\" onerror=\"this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\\'http://www.w3.org/2000/svg\\' width=\\'640\\' height=\\'250\\' viewBox=\\'0 0 640 250\\'><rect fill=\\'%231e3a8a\\' width=\\'640\\' height=\\'250\\'/><text fill=\\'%23ffffff\\' font-family=\\'sans-serif\\' font-size=\\'22\\' font-weight=\\'bold\\' x=\\'50%25\\' y=\\'50%25\\' dominant-baseline=\\'middle\\' text-anchor=\\'middle\\'>Apex VIP Early Access</text></svg>';\" style=\"width:100%;height:100%;object-fit:cover;\"/>" +
                    "    <span style=\"position:absolute;top:12px;left:14px;background:rgba(0,0,0,0.75);color:#fff;padding:3px 10px;border-radius:6px;font-size:11px;font-weight:bold;\">Exclusive Interstitial Ad</span>" +
                    "  </div>" +
                    "  <div style=\"padding:16px 20px;flex:1;display:flex;flex-direction:column;justify-content:space-between;background:#1e293b;\">" +
                    "    <div>" +
                    "      <div style=\"font-size:17px;font-weight:bold;margin-bottom:6px;\">" + titleText + "</div>" +
                    "      <div style=\"font-size:12px;color:#cbd5e1;line-height:1.5;\">" + descText + "</div>" +
                    "    </div>" +
                    "    <div style=\"display:flex;justify-content:space-between;align-items:center;\">" +
                    "      <span style=\"font-size:10px;color:#94a3b8;\">Ads by Vistara Exchange</span>" +
                    "      <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"background:#2563eb;color:#ffffff;text-decoration:none;font-size:12px;font-weight:bold;padding:8px 20px;border-radius:6px;\">Claim Offer Now →</a>" +
                    "    </div>" +
                    "  </div>" +
                    "</div>";
        }
        // 4. Horizontal Poster / Leaderboard (e.g. 728x90, 970x250, 320x50)
        else if (pw > ph * 2.2) {
            String leftThumb = (imgUrl != null && !imgUrl.isBlank())
                    ? "<img src=\"" + imgUrl + "\" alt=\"" + titleText + "\" onerror=\"this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\\'http://www.w3.org/2000/svg\\' width=\\'70\\' height=\\'70\\' viewBox=\\'0 0 70 70\\'><rect fill=\\'%232563eb\\' width=\\'70\\' height=\\'70\\'/><text fill=\\'%23ffffff\\' font-family=\\'sans-serif\\' font-size=\\'12\\' font-weight=\\'bold\\' x=\\'50%25\\' y=\\'50%25\\' dominant-baseline=\\'middle\\' text-anchor=\\'middle\\'>AD</text></svg>';\" style=\"width:70px;height:70px;object-fit:cover;border-radius:6px;flex-shrink:0;\"/>"
                    : "<div style=\"width:60px;height:60px;background:#2563eb;color:#fff;border-radius:6px;display:flex;align-items:center;justify-content:center;font-weight:bold;font-size:12px;flex-shrink:0;\">AD</div>";

            html = "<div style=\"width:100%;height:100%;box-sizing:border-box;border:1px solid #e2e8f0;background:#ffffff;font-family:system-ui,-apple-system,sans-serif;display:flex;align-items:center;padding:8px 16px;overflow:hidden;\">" +
                    "  <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"text-decoration:none;color:inherit;display:flex;align-items:center;width:100%;height:100%;gap:12px;\">" +
                    leftThumb +
                    "    <div style=\"flex:1;min-width:0;\">" +
                    "      <div style=\"font-size:14px;font-weight:bold;color:#0f172a;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;\">" + titleText + "</div>" +
                    "      <div style=\"font-size:12px;color:#64748b;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;\">" + descText + "</div>" +
                    "    </div>" +
                    "    <div style=\"display:flex;flex-direction:column;align-items:flex-end;gap:4px;flex-shrink:0;\">" +
                    "      <span style=\"background:#2563eb;color:#ffffff;font-size:12px;font-weight:600;padding:6px 14px;border-radius:6px;\">Visit Site</span>" +
                    "      <span style=\"font-size:9px;color:#94a3b8;\">Ads by Vistara</span>" +
                    "    </div>" +
                    "  </a>" +
                    "</div>";
        }
        // 2. Vertical Skyscraper / Half-Page Poster (e.g. 160x600, 300x600)
        else if (ph > pw * 1.8) {
            String posterImg = (imgUrl != null && !imgUrl.isBlank())
                    ? "<img src=\"" + imgUrl + "\" alt=\"" + titleText + "\" onerror=\"this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\\'http://www.w3.org/2000/svg\\' width=\\'300\\' height=\\'250\\' viewBox=\\'0 0 300 250\\'><rect fill=\\'%231e3a8a\\' width=\\'300\\' height=\\'250\\'/><text fill=\\'%23ffffff\\' font-family=\\'sans-serif\\' font-size=\\'18\\' font-weight=\\'bold\\' x=\\'50%25\\' y=\\'50%25\\' dominant-baseline=\\'middle\\' text-anchor=\\'middle\\'>Vistara Ads</text></svg>';\" style=\"width:100%;height:55%;object-fit:cover;\"/>"
                    : "<div style=\"width:100%;height:45%;background:linear-gradient(135deg, #1e3a8a, #2563eb);display:flex;align-items:center;justify-content:center;color:#fff;font-weight:bold;font-size:18px;text-align:center;padding:12px;\">" + titleText + "</div>";

            html = "<div style=\"width:100%;height:100%;box-sizing:border-box;border:1px solid #e2e8f0;background:#ffffff;font-family:system-ui,-apple-system,sans-serif;overflow:hidden;display:flex;flex-direction:column;\">" +
                    "  <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"text-decoration:none;color:inherit;display:flex;flex-direction:column;height:100%;\">" +
                    posterImg +
                    "    <div style=\"padding:14px;flex:1;display:flex;flex-direction:column;justify-content:space-between;\">" +
                    "      <div>" +
                    "        <div style=\"font-size:15px;font-weight:bold;color:#0f172a;margin-bottom:8px;\">" + titleText + "</div>" +
                    "        <div style=\"font-size:12px;color:#64748b;line-height:1.4;\">" + descText + "</div>" +
                    "      </div>" +
                    "      <div>" +
                    "        <div style=\"background:#2563eb;color:#ffffff;text-align:center;font-size:13px;font-weight:600;padding:8px;border-radius:6px;margin-bottom:6px;\">Learn More</div>" +
                    "        <div style=\"font-size:9px;color:#94a3b8;text-align:center;\">Ads by Vistara</div>" +
                    "      </div>" +
                    "    </div>" +
                    "  </a>" +
                    "</div>";
        }
        // 3. Medium / Large Rectangle Poster (e.g. 300x250, 336x280)
        else {
            String imgTag = (imgUrl != null && !imgUrl.isBlank())
                    ? "<img src=\"" + imgUrl + "\" alt=\"" + titleText + "\" onerror=\"this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\\'http://www.w3.org/2000/svg\\' width=\\'300\\' height=\\'160\\' viewBox=\\'0 0 300 160\\'><rect fill=\\'%231e88e5\\' width=\\'300\\' height=\\'160\\'/><text fill=\\'%23ffffff\\' font-family=\\'sans-serif\\' font-size=\\'18\\' font-weight=\\'bold\\' x=\\'50%25\\' y=\\'50%25\\' dominant-baseline=\\'middle\\' text-anchor=\\'middle\\'>Apex Sneakers</text></svg>';\" style=\"width:100%;height:62%;object-fit:cover;\"/>"
                    : "<div style=\"width:100%;height:52%;background:linear-gradient(135deg, #1e88e5, #1565c0);display:flex;align-items:center;justify-content:center;color:#fff;font-weight:bold;font-size:16px;\">" + titleText + "</div>";

            html = "<div style=\"width:100%;height:100%;box-sizing:border-box;border:1px solid #e0e0e0;border-radius:6px;overflow:hidden;position:relative;background:#ffffff;font-family:system-ui,-apple-system,sans-serif;\">" +
                    "  <a href=\"" + clickUrl + "\" target=\"_blank\" rel=\"noopener\" style=\"text-decoration:none;color:inherit;display:flex;flex-direction:column;height:100%;\">" +
                    imgTag +
                    "    <div style=\"padding:8px 10px;flex:1;display:flex;flex-direction:column;justify-content:space-between;\">" +
                    "      <div>" +
                    "        <div style=\"font-size:13px;font-weight:bold;color:#212121;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;\">" + titleText + "</div>" +
                    "        <div style=\"font-size:11px;color:#616161;overflow:hidden;text-overflow:ellipsis;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;\">" + descText + "</div>" +
                    "      </div>" +
                    "      <div style=\"display:flex;justify-content:space-between;align-items:center;\">" +
                    "        <span style=\"font-size:9px;color:#9e9e9e;\">Ads by Vistara</span>" +
                    "        <span style=\"background:#2563eb;color:#fff;font-size:10px;font-weight:bold;padding:3px 8px;border-radius:4px;\">Learn More</span>" +
                    "      </div>" +
                    "    </div>" +
                    "  </a>" +
                    "</div>";
        }

        AdServeDTOs.CreativePayload payload = new AdServeDTOs.CreativePayload(
                winner.creative.getId(),
                winner.campaign.getId(),
                winner.creative.getTitle(),
                winner.creative.getDescription(),
                winner.creative.getImageUrl(),
                winner.creative.getLandingUrl(),
                placement.getWidth(),
                placement.getHeight(),
                winner.creative.getFormat(),
                html
        );

        recordAdRequest(requestId, placement.getId(), clientIp, userAgent, req.getCountry(), req.getDevice(), true);

        return AdServeDTOs.AdResponseDto.filled(
                requestId,
                placement.getId(),
                payload,
                impressionUrl,
                clickUrl,
                expiry
        );
    }

    private void recordAdRequest(String requestId, String placementId, String ip, String ua, String country, String device, boolean filled) {
        AdRequest req = new AdRequest(requestId, placementId, ip, ua, country, device, filled);
        adRequestRepository.save(req);
    }

    private static class Candidate {
        final Campaign campaign;
        final Creative creative;
        final long ecpmMicros;

        Candidate(Campaign campaign, Creative creative, long ecpmMicros) {
            this.campaign = campaign;
            this.creative = creative;
            this.ecpmMicros = ecpmMicros;
        }
    }
}
