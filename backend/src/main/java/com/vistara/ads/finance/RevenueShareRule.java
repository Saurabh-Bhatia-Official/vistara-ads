package com.vistara.ads.finance;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "revenue_share_rules")
public class RevenueShareRule {
    @Id
    private String id;

    @Column(name = "publisher_percentage", nullable = false)
    private BigDecimal publisherPercentage;

    @Column(name = "platform_percentage", nullable = false)
    private BigDecimal platformPercentage;

    @Column(name = "is_active", nullable = false)
    private boolean isActive;

    @Column(name = "effective_from", nullable = false)
    private Instant effectiveFrom;

    public RevenueShareRule() {}

    public RevenueShareRule(String id, BigDecimal publisherPercentage, BigDecimal platformPercentage, boolean isActive) {
        this.id = id;
        this.publisherPercentage = publisherPercentage;
        this.platformPercentage = platformPercentage;
        this.isActive = isActive;
        this.effectiveFrom = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public BigDecimal getPublisherPercentage() { return publisherPercentage; }
    public void setPublisherPercentage(BigDecimal publisherPercentage) { this.publisherPercentage = publisherPercentage; }
    public BigDecimal getPlatformPercentage() { return platformPercentage; }
    public void setPlatformPercentage(BigDecimal platformPercentage) { this.platformPercentage = platformPercentage; }
    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }
    public Instant getEffectiveFrom() { return effectiveFrom; }
    public void setEffectiveFrom(Instant effectiveFrom) { this.effectiveFrom = effectiveFrom; }
}
