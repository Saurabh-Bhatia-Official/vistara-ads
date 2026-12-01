package com.vistara.ads.fraud;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "fraud_alerts")
public class FraudAlert {
    @Id
    private String id;

    @Column(name = "entity_type", nullable = false)
    private String entityType; // PUBLISHER, PLACEMENT, CAMPAIGN

    @Column(name = "entity_id", nullable = false)
    private String entityId;

    @Column(nullable = false)
    private String severity; // LOW, MEDIUM, HIGH, CRITICAL

    @Column(nullable = false)
    private String description;

    @Column(nullable = false)
    private String status; // OPEN, RESOLVED, DISMISSED

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public FraudAlert() {}

    public FraudAlert(String id, String entityType, String entityId, String severity, String description) {
        this.id = id;
        this.entityType = entityType;
        this.entityId = entityId;
        this.severity = severity;
        this.description = description;
        this.status = "OPEN";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getEntityType() { return entityType; }
    public void setEntityType(String entityType) { this.entityType = entityType; }
    public String getEntityId() { return entityId; }
    public void setEntityId(String entityId) { this.entityId = entityId; }
    public String getSeverity() { return severity; }
    public void setSeverity(String severity) { this.severity = severity; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
