package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "ab_experiments")
public class AbExperiment {

    @Id
    @Column(length = 36)
    private String id;

    @Column(name = "advertiser_id", nullable = false, length = 36)
    private String advertiserId;

    @Column(nullable = false)
    private String name;

    @Column(name = "campaign_a_id", nullable = false, length = 36)
    private String campaignAId;

    @Column(name = "campaign_b_id", nullable = false, length = 36)
    private String campaignBId;

    @Column(name = "split_percentage", nullable = false)
    private int splitPercentage = 50;

    @Column(nullable = false, length = 50)
    private String metric = "CTR"; // CTR, ROAS, CONVERSIONS

    @Column(nullable = false, length = 50)
    private String status = "RUNNING"; // RUNNING, PAUSED, COMPLETED

    @Column(name = "winner_campaign_id", length = 36)
    private String winnerCampaignId;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public AbExperiment() {}

    public AbExperiment(String advertiserId, String name, String campaignAId, String campaignBId, int splitPercentage, String metric) {
        this.id = "ab_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        this.advertiserId = advertiserId;
        this.name = name;
        this.campaignAId = campaignAId;
        this.campaignBId = campaignBId;
        this.splitPercentage = splitPercentage;
        this.metric = metric;
        this.status = "RUNNING";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getAdvertiserId() { return advertiserId; }
    public void setAdvertiserId(String advertiserId) { this.advertiserId = advertiserId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getCampaignAId() { return campaignAId; }
    public void setCampaignAId(String campaignAId) { this.campaignAId = campaignAId; }
    public String getCampaignBId() { return campaignBId; }
    public void setCampaignBId(String campaignBId) { this.campaignBId = campaignBId; }
    public int getSplitPercentage() { return splitPercentage; }
    public void setSplitPercentage(int splitPercentage) { this.splitPercentage = splitPercentage; }
    public String getMetric() { return metric; }
    public void setMetric(String metric) { this.metric = metric; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getWinnerCampaignId() { return winnerCampaignId; }
    public void setWinnerCampaignId(String winnerCampaignId) { this.winnerCampaignId = winnerCampaignId; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
