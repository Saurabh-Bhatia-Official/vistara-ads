package com.vistara.ads.tracking;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "impressions")
public class Impression {
    @Id
    private String id;

    @Column(name = "request_id")
    private String requestId;

    @Column(name = "placement_id", nullable = false)
    private String placementId;

    @Column(name = "campaign_id", nullable = false)
    private String campaignId;

    @Column(name = "creative_id", nullable = false)
    private String creativeId;

    @Column(name = "bid_micros", nullable = false)
    private long bidMicros;

    @Column(name = "publisher_share_micros", nullable = false)
    private long publisherShareMicros;

    @Column(name = "platform_revenue_micros", nullable = false)
    private long platformRevenueMicros;

    @Column(name = "pricing_model", nullable = false)
    private String pricingModel;

    @Column(nullable = false)
    private String status; // VALID, SUSPECTED, INVALID

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Impression() {}

    public Impression(
            String id, String requestId, String placementId, String campaignId,
            String creativeId, long bidMicros, long publisherShareMicros,
            long platformRevenueMicros, String pricingModel, String status) {
        this.id = id;
        this.requestId = requestId;
        this.placementId = placementId;
        this.campaignId = campaignId;
        this.creativeId = creativeId;
        this.bidMicros = bidMicros;
        this.publisherShareMicros = publisherShareMicros;
        this.platformRevenueMicros = platformRevenueMicros;
        this.pricingModel = pricingModel;
        this.status = status;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getRequestId() { return requestId; }
    public void setRequestId(String requestId) { this.requestId = requestId; }
    public String getPlacementId() { return placementId; }
    public void setPlacementId(String placementId) { this.placementId = placementId; }
    public String getCampaignId() { return campaignId; }
    public void setCampaignId(String campaignId) { this.campaignId = campaignId; }
    public String getCreativeId() { return creativeId; }
    public void setCreativeId(String creativeId) { this.creativeId = creativeId; }
    public long getBidMicros() { return bidMicros; }
    public void setBidMicros(long bidMicros) { this.bidMicros = bidMicros; }
    public long getPublisherShareMicros() { return publisherShareMicros; }
    public void setPublisherShareMicros(long publisherShareMicros) { this.publisherShareMicros = publisherShareMicros; }
    public long getPlatformRevenueMicros() { return platformRevenueMicros; }
    public void setPlatformRevenueMicros(long platformRevenueMicros) { this.platformRevenueMicros = platformRevenueMicros; }
    public String getPricingModel() { return pricingModel; }
    public void setPricingModel(String pricingModel) { this.pricingModel = pricingModel; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
