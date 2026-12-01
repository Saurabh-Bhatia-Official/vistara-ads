package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "audience_segments")
public class AudienceSegment {

    @Id
    @Column(length = 36)
    private String id;

    @Column(name = "advertiser_id", nullable = false, length = 36)
    private String advertiserId;

    @Column(nullable = false, length = 255)
    private String name;

    @Column(nullable = false, length = 50)
    private String type; // RETARGETING, INTEREST, DEMOGRAPHIC

    @Column(length = 2000)
    private String definition;

    @Column(name = "estimated_reach", nullable = false)
    private Long estimatedReach;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public AudienceSegment() {}

    public AudienceSegment(String advertiserId, String name, String type, String definition, Long estimatedReach) {
        this.id = "seg_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        this.advertiserId = advertiserId;
        this.name = name;
        this.type = type;
        this.definition = definition;
        this.estimatedReach = estimatedReach != null ? estimatedReach : 0L;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getAdvertiserId() { return advertiserId; }
    public void setAdvertiserId(String advertiserId) { this.advertiserId = advertiserId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getDefinition() { return definition; }
    public void setDefinition(String definition) { this.definition = definition; }

    public Long getEstimatedReach() { return estimatedReach; }
    public void setEstimatedReach(Long estimatedReach) { this.estimatedReach = estimatedReach; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
