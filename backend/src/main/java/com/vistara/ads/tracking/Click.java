package com.vistara.ads.tracking;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "clicks")
public class Click {
    @Id
    private String id;

    @Column(name = "impression_id", nullable = false)
    private String impressionId;

    @Column(name = "placement_id", nullable = false)
    private String placementId;

    @Column(name = "campaign_id", nullable = false)
    private String campaignId;

    @Column(name = "creative_id", nullable = false)
    private String creativeId;

    @Column(name = "cost_micros", nullable = false)
    private long costMicros;

    @Column(name = "publisher_share_micros", nullable = false)
    private long publisherShareMicros;

    @Column(name = "platform_revenue_micros", nullable = false)
    private long platformRevenueMicros;

    @Column(nullable = false)
    private String status; // VALID, SUSPECTED, INVALID

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Click() {}

    public Click(
            String id, String impressionId, String placementId, String campaignId,
            String creativeId, long costMicros, long publisherShareMicros,
            long platformRevenueMicros, String status) {
        this.id = id;
        this.impressionId = impressionId;
        this.placementId = placementId;
        this.campaignId = campaignId;
        this.creativeId = creativeId;
        this.costMicros = costMicros;
        this.publisherShareMicros = publisherShareMicros;
        this.platformRevenueMicros = platformRevenueMicros;
        this.status = status;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getImpressionId() { return impressionId; }
    public void setImpressionId(String impressionId) { this.impressionId = impressionId; }
    public String getPlacementId() { return placementId; }
    public void setPlacementId(String placementId) { this.placementId = placementId; }
    public String getCampaignId() { return campaignId; }
    public void setCampaignId(String campaignId) { this.campaignId = campaignId; }
    public String getCreativeId() { return creativeId; }
    public void setCreativeId(String creativeId) { this.creativeId = creativeId; }
    public long getCostMicros() { return costMicros; }
    public void setCostMicros(long costMicros) { this.costMicros = costMicros; }
    public long getPublisherShareMicros() { return publisherShareMicros; }
    public void setPublisherShareMicros(long publisherShareMicros) { this.publisherShareMicros = publisherShareMicros; }
    public long getPlatformRevenueMicros() { return platformRevenueMicros; }
    public void setPlatformRevenueMicros(long platformRevenueMicros) { this.platformRevenueMicros = platformRevenueMicros; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
