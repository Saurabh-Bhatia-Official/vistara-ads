package com.vistara.ads.tracking;

import com.vistara.ads.advertiser.Advertiser;
import com.vistara.ads.advertiser.AdvertiserRepository;
import com.vistara.ads.advertiser.Campaign;
import com.vistara.ads.advertiser.CampaignRepository;
import com.vistara.ads.advertiser.Creative;
import com.vistara.ads.advertiser.CreativeRepository;
import com.vistara.ads.finance.DoubleEntryLedgerService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.UUID;

@RestController
@RequestMapping("/t")
@Tag(name = "Tracking", description = "High-throughput impression, click and conversion capture endpoints")
public class TrackingController {

    private final TrackingTokenService tokenService;
    private final ImpressionRepository impressionRepository;
    private final ClickRepository clickRepository;
    private final ConversionRepository conversionRepository;
    private final CampaignRepository campaignRepository;
    private final CreativeRepository creativeRepository;
    private final AdvertiserRepository advertiserRepository;
    private final DoubleEntryLedgerService ledgerService;

    // 1x1 transparent GIF bytes
    private static final byte[] PIXEL_GIF = new byte[]{
            0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 0x01, 0x00, 0x01, 0x00, (byte) 0x80, 0x00, 0x00,
            (byte) 0xff, (byte) 0xff, (byte) 0xff, 0x00, 0x00, 0x00, 0x21, (byte) 0xf9, 0x04,
            0x01, 0x00, 0x00, 0x00, 0x00, 0x2c, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00,
            0x00, 0x02, 0x02, 0x44, 0x01, 0x00, 0x3b
    };

    public TrackingController(
            TrackingTokenService tokenService,
            ImpressionRepository impressionRepository,
            ClickRepository clickRepository,
            ConversionRepository conversionRepository,
            CampaignRepository campaignRepository,
            CreativeRepository creativeRepository,
            AdvertiserRepository advertiserRepository,
            DoubleEntryLedgerService ledgerService) {
        this.tokenService = tokenService;
        this.impressionRepository = impressionRepository;
        this.clickRepository = clickRepository;
        this.conversionRepository = conversionRepository;
        this.campaignRepository = campaignRepository;
        this.creativeRepository = creativeRepository;
        this.advertiserRepository = advertiserRepository;
        this.ledgerService = ledgerService;
    }

    @GetMapping("/i/{token}")
    @Operation(summary = "Impression tracking beacon")
    public ResponseEntity<byte[]> trackImpression(@PathVariable("token") String token) {
        try {
            TrackingTokenService.TokenPayload payload = tokenService.verifyToken(token);

            if (!impressionRepository.existsByRequestId(payload.requestId)) {
                long pubShare = 0L;
                long platRev = 0L;

                if ("CPM".equalsIgnoreCase(payload.pricingModel)) {
                    long cost = Math.max(1L, payload.bidMicros / 1000L);
                    Campaign camp = campaignRepository.findById(payload.campaignId).orElse(null);
                    if (camp != null) {
                        Advertiser adv = advertiserRepository.findById(camp.getAdvertiserId()).orElse(null);
                        if (adv != null && adv.getBalanceMicros() >= cost) {
                            DoubleEntryLedgerService.SettlementResult res = ledgerService.settleEventSpend(
                                    adv, cost, "imp_" + payload.requestId, "IMPRESSION_SETTLEMENT", "CPM Impression Settlement");
                            pubShare = res.publisherShareMicros;
                            platRev = res.platformRevenueMicros;
                            camp.setSpentMicros(camp.getSpentMicros() + cost);
                            campaignRepository.save(camp);
                        }
                    }
                }

                String impId = "imp_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
                Impression impression = new Impression(
                        impId,
                        payload.requestId,
                        payload.placementId,
                        payload.campaignId,
                        payload.creativeId,
                        payload.bidMicros,
                        pubShare,
                        platRev,
                        payload.pricingModel,
                        "VALID"
                );
                impressionRepository.save(impression);
            }
        } catch (Exception e) {
            // Log warning and still return 200 pixel to avoid breaking client beacons
        }

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.IMAGE_GIF);
        headers.setCacheControl("no-store, no-cache, must-revalidate");
        return new ResponseEntity<>(PIXEL_GIF, headers, HttpStatus.OK);
    }

    @GetMapping("/c/{token}")
    @Operation(summary = "Click tracking and redirect")
    public void trackClick(@PathVariable("token") String token, HttpServletResponse response) throws IOException {
        String destinationUrl = "https://vistara.io";
        try {
            TrackingTokenService.TokenPayload payload = tokenService.verifyToken(token);
            Creative creative = creativeRepository.findById(payload.creativeId).orElse(null);
            if (creative != null && creative.getLandingUrl() != null && !creative.getLandingUrl().isBlank()) {
                destinationUrl = creative.getLandingUrl();
            }

            long pubShare = 0L;
            long platRev = 0L;
            long cost = 0L;

            if ("CPC".equalsIgnoreCase(payload.pricingModel)) {
                cost = payload.bidMicros;
                Campaign camp = campaignRepository.findById(payload.campaignId).orElse(null);
                if (camp != null) {
                    Advertiser adv = advertiserRepository.findById(camp.getAdvertiserId()).orElse(null);
                    if (adv != null && adv.getBalanceMicros() >= cost) {
                        String idemp = "clk_" + payload.requestId + "_" + (System.currentTimeMillis() / 60000);
                        DoubleEntryLedgerService.SettlementResult res = ledgerService.settleEventSpend(
                                adv, cost, idemp, "CLICK_SETTLEMENT", "CPC Click Settlement");
                        pubShare = res.publisherShareMicros;
                        platRev = res.platformRevenueMicros;
                        camp.setSpentMicros(camp.getSpentMicros() + cost);
                        campaignRepository.save(camp);
                    }
                }
            }

            String clkId = "clk_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
            Click click = new Click(
                    clkId,
                    payload.requestId,
                    payload.placementId,
                    payload.campaignId,
                    payload.creativeId,
                    cost,
                    pubShare,
                    platRev,
                    "VALID"
            );
            clickRepository.save(click);

        } catch (Exception e) {
            // Failed verification
        }

        response.sendRedirect(destinationUrl);
    }

    @GetMapping("/conv")
    @CrossOrigin(origins = "*")
    @Operation(summary = "Record conversion event via 1x1 iframe or image tracking pixel")
    public ResponseEntity<?> trackConversionPixel(
            @RequestHeader(value = HttpHeaders.ACCEPT, required = false) String acceptHeader,
            @RequestParam(value = "clickId", required = false) String clickId,
            @RequestParam("campaignId") String campaignId,
            @RequestParam(value = "action", defaultValue = "PURCHASE") String action,
            @RequestParam(value = "valueMicros", defaultValue = "0") long valueMicros) {
        String convId = "cnv_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Conversion conv = new Conversion(convId, clickId, campaignId, action, valueMicros);
        conversionRepository.save(conv);

        HttpHeaders headers = new HttpHeaders();
        headers.setCacheControl("no-store, no-cache, must-revalidate, max-age=0");
        headers.setPragma("no-cache");

        // If requested inside an <iframe> (browser sends text/html), return a transparent empty HTML page
        if (acceptHeader != null && acceptHeader.contains("text/html")) {
            headers.setContentType(MediaType.TEXT_HTML);
            String html = "<!DOCTYPE html><html><head><meta charset=\"UTF-8\"><title>Conversion</title></head><body style=\"margin:0;padding:0;background:transparent;\"></body></html>";
            return new ResponseEntity<>(html, headers, HttpStatus.OK);
        }

        // Image or fallback response: 1x1 transparent GIF
        headers.setContentType(MediaType.IMAGE_GIF);
        return new ResponseEntity<>(PIXEL_GIF, headers, HttpStatus.OK);
    }

    @PostMapping("/conv")
    @CrossOrigin(origins = "*")
    @Operation(summary = "Record conversion event via POST/S2S")
    public ResponseEntity<Void> trackConversion(
            @RequestParam(value = "clickId", required = false) String clickId,
            @RequestParam("campaignId") String campaignId,
            @RequestParam(value = "action", defaultValue = "PURCHASE") String action,
            @RequestParam(value = "valueMicros", defaultValue = "0") long valueMicros) {
        String convId = "cnv_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Conversion conv = new Conversion(convId, clickId, campaignId, action, valueMicros);
        conversionRepository.save(conv);
        return ResponseEntity.ok().build();
    }
}
