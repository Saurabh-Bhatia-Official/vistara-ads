package com.vistara.ads.advertiser;

import com.vistara.ads.finance.DoubleEntryLedgerService;
import com.vistara.ads.finance.Transaction;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class AdvertiserService {

    private final AdvertiserRepository advertiserRepository;
    private final CampaignRepository campaignRepository;
    private final CreativeRepository creativeRepository;
    private final DoubleEntryLedgerService ledgerService;

    public AdvertiserService(
            AdvertiserRepository advertiserRepository,
            CampaignRepository campaignRepository,
            CreativeRepository creativeRepository,
            DoubleEntryLedgerService ledgerService) {
        this.advertiserRepository = advertiserRepository;
        this.campaignRepository = campaignRepository;
        this.creativeRepository = creativeRepository;
        this.ledgerService = ledgerService;
    }

    public Advertiser getAdvertiserByUserId(String userId) {
        return advertiserRepository.findByUserId(userId)
                .orElseThrow(() -> new IllegalArgumentException("Advertiser not found for user: " + userId));
    }

    public Advertiser getAdvertiserById(String advertiserId) {
        return advertiserRepository.findById(advertiserId)
                .orElseThrow(() -> new IllegalArgumentException("Advertiser not found: " + advertiserId));
    }

    @Transactional
    public Transaction topUp(String advertiserId, AdvertiserDTOs.TopUpRequest req) {
        Advertiser advertiser = getAdvertiserById(advertiserId);
        String idempotencyKey = req.getReferenceNumber() != null ? req.getReferenceNumber() : UUID.randomUUID().toString();
        String desc = "Balance top-up via " + (req.getPaymentMethod() != null ? req.getPaymentMethod() : "MANUAL_TRANSFER");
        return ledgerService.recordTopUp(advertiser, req.getAmountMicros(), idempotencyKey, desc);
    }

    @Transactional
    public Campaign createCampaign(String advertiserId, AdvertiserDTOs.CreateCampaignRequest req) {
        Advertiser advertiser = getAdvertiserById(advertiserId);
        String campId = "cmp_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Campaign campaign = new Campaign(
                campId,
                advertiser.getId(),
                req.getName(),
                req.getPricingModel(),
                req.getBidMicros(),
                req.getDailyBudgetMicros(),
                req.getTotalBudgetMicros(),
                req.getTargetCountry(),
                req.getTargetDevice()
        );
        return campaignRepository.save(campaign);
    }

    public List<Campaign> getCampaigns(String advertiserId) {
        return campaignRepository.findByAdvertiserId(advertiserId);
    }

    public Campaign getCampaignById(String campaignId) {
        return campaignRepository.findById(campaignId)
                .orElseThrow(() -> new IllegalArgumentException("Campaign not found: " + campaignId));
    }

    @Transactional
    public Campaign updateCampaignStatus(String campaignId, String status) {
        Campaign campaign = getCampaignById(campaignId);
        campaign.setStatus(status);
        return campaignRepository.save(campaign);
    }

    @Transactional
    public Creative createCreative(String advertiserId, AdvertiserDTOs.CreateCreativeRequest req) {
        Campaign campaign = getCampaignById(req.getCampaignId());
        if (!campaign.getAdvertiserId().equals(advertiserId)) {
            throw new IllegalArgumentException("Unauthorized campaign access");
        }

        String crtId = "crt_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        int w = req.getWidth() > 0 ? req.getWidth() : 300;
        int h = req.getHeight() > 0 ? req.getHeight() : 250;
        Creative creative = new Creative(
                crtId,
                campaign.getId(),
                req.getName(),
                req.getFormat(),
                w,
                h,
                req.getImageUrl(),
                req.getTitle(),
                req.getDescription(),
                req.getLandingUrl()
        );
        return creativeRepository.save(creative);
    }

    public List<Creative> getCreatives(String campaignId) {
        return creativeRepository.findByCampaignId(campaignId);
    }

    @Transactional
    public Creative updateCreative(String advertiserId, String creativeId, AdvertiserDTOs.UpdateCreativeRequest req) {
        Creative creative = creativeRepository.findById(creativeId)
                .orElseThrow(() -> new IllegalArgumentException("Creative not found: " + creativeId));
        Campaign campaign = getCampaignById(creative.getCampaignId());
        if (!campaign.getAdvertiserId().equals(advertiserId)) {
            throw new IllegalArgumentException("Unauthorized creative access");
        }

        if (req.getName() != null && !req.getName().isBlank()) creative.setName(req.getName());
        if (req.getFormat() != null && !req.getFormat().isBlank()) creative.setFormat(req.getFormat());
        if (req.getWidth() > 0) creative.setWidth(req.getWidth());
        if (req.getHeight() > 0) creative.setHeight(req.getHeight());
        if (req.getImageUrl() != null && !req.getImageUrl().isBlank()) creative.setImageUrl(req.getImageUrl());
        if (req.getTitle() != null && !req.getTitle().isBlank()) creative.setTitle(req.getTitle());
        if (req.getDescription() != null) creative.setDescription(req.getDescription());
        if (req.getLandingUrl() != null && !req.getLandingUrl().isBlank()) creative.setLandingUrl(req.getLandingUrl());
        if (req.getStatus() != null && !req.getStatus().isBlank()) creative.setStatus(req.getStatus());

        return creativeRepository.save(creative);
    }

    @Transactional
    public void deleteCreative(String advertiserId, String creativeId) {
        Creative creative = creativeRepository.findById(creativeId)
                .orElseThrow(() -> new IllegalArgumentException("Creative not found: " + creativeId));
        Campaign campaign = getCampaignById(creative.getCampaignId());
        if (!campaign.getAdvertiserId().equals(advertiserId)) {
            throw new IllegalArgumentException("Unauthorized creative access");
        }
        creativeRepository.delete(creative);
    }
}
