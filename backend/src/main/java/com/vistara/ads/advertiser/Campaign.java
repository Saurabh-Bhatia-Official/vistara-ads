package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "campaigns")
public class Campaign {
    @Id
    private String id;

    @Column(name = "advertiser_id", nullable = false)
    private String advertiserId;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String status; // DRAFT, PENDING_REVIEW, APPROVED, ACTIVE, PAUSED, COMPLETED, TERMINATED

    @Column(name = "pricing_model", nullable = false)
    private String pricingModel; // CPM, CPC

    @Column(name = "bid_micros", nullable = false)
    private long bidMicros;

    @Column(name = "daily_budget_micros", nullable = false)
    private long dailyBudgetMicros;

    @Column(name = "total_budget_micros", nullable = false)
    private long totalBudgetMicros;

    @Column(name = "spent_micros", nullable = false)
    private long spentMicros;

    @Column(name = "target_country")
    private String targetCountry;

    @Column(name = "target_device")
    private String targetDevice;

    @Column(name = "start_time")
    private Instant startTime;

    @Column(name = "end_time")
    private Instant endTime;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Campaign() {}

    public Campaign(
            String id, String advertiserId, String name, String pricingModel,
            long bidMicros, long dailyBudgetMicros, long totalBudgetMicros,
            String targetCountry, String targetDevice) {
        this.id = id;
        this.advertiserId = advertiserId;
        this.name = name;
        this.pricingModel = pricingModel;
        this.bidMicros = bidMicros;
        this.dailyBudgetMicros = dailyBudgetMicros;
        this.totalBudgetMicros = totalBudgetMicros;
        this.spentMicros = 0L;
        this.targetCountry = targetCountry;
        this.targetDevice = targetDevice;
        this.status = "ACTIVE"; // or DRAFT/PENDING_REVIEW
        this.startTime = Instant.now();
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getAdvertiserId() { return advertiserId; }
    public void setAdvertiserId(String advertiserId) { this.advertiserId = advertiserId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getPricingModel() { return pricingModel; }
    public void setPricingModel(String pricingModel) { this.pricingModel = pricingModel; }
    public long getBidMicros() { return bidMicros; }
    public void setBidMicros(long bidMicros) { this.bidMicros = bidMicros; }
    public long getDailyBudgetMicros() { return dailyBudgetMicros; }
    public void setDailyBudgetMicros(long dailyBudgetMicros) { this.dailyBudgetMicros = dailyBudgetMicros; }
    public long getTotalBudgetMicros() { return totalBudgetMicros; }
    public void setTotalBudgetMicros(long totalBudgetMicros) { this.totalBudgetMicros = totalBudgetMicros; }
    public long getSpentMicros() { return spentMicros; }
    public void setSpentMicros(long spentMicros) { this.spentMicros = spentMicros; }
    public String getTargetCountry() { return targetCountry; }
    public void setTargetCountry(String targetCountry) { this.targetCountry = targetCountry; }
    public String getTargetDevice() { return targetDevice; }
    public void setTargetDevice(String targetDevice) { this.targetDevice = targetDevice; }
    public Instant getStartTime() { return startTime; }
    public void setStartTime(Instant startTime) { this.startTime = startTime; }
    public Instant getEndTime() { return endTime; }
    public void setEndTime(Instant endTime) { this.endTime = endTime; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
