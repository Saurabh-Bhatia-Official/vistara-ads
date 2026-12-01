package com.vistara.ads.marketplace;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "direct_deals")
public class DirectDeal {

    @Id
    @Column(name = "id", length = 36)
    private String id;

    @Column(name = "advertiser_id", nullable = false, length = 36)
    private String advertiserId;

    @Column(name = "publisher_id", nullable = false, length = 36)
    private String publisherId;

    @Column(name = "placement_id", nullable = false, length = 36)
    private String placementId;

    @Column(name = "deal_name", nullable = false, length = 255)
    private String dealName;

    @Column(name = "fixed_cpm_micros", nullable = false)
    private Long fixedCpmMicros;

    @Column(name = "status", nullable = false, length = 50)
    private String status; // ACTIVE, PAUSED, EXPIRED

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public DirectDeal() {}

    public DirectDeal(String id, String advertiserId, String publisherId, String placementId, String dealName, Long fixedCpmMicros, String status) {
        this.id = id;
        this.advertiserId = advertiserId;
        this.publisherId = publisherId;
        this.placementId = placementId;
        this.dealName = dealName;
        this.fixedCpmMicros = fixedCpmMicros;
        this.status = status != null ? status : "ACTIVE";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getAdvertiserId() { return advertiserId; }
    public void setAdvertiserId(String advertiserId) { this.advertiserId = advertiserId; }

    public String getPublisherId() { return publisherId; }
    public void setPublisherId(String publisherId) { this.publisherId = publisherId; }

    public String getPlacementId() { return placementId; }
    public void setPlacementId(String placementId) { this.placementId = placementId; }

    public String getDealName() { return dealName; }
    public void setDealName(String dealName) { this.dealName = dealName; }

    public Long getFixedCpmMicros() { return fixedCpmMicros; }
    public void setFixedCpmMicros(Long fixedCpmMicros) { this.fixedCpmMicros = fixedCpmMicros; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
