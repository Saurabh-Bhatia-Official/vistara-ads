package com.vistara.ads.policy;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "appeals")
public class Appeal {
    @Id
    private String id;

    @Column(name = "violation_id", nullable = false)
    private String violationId;

    @Column(nullable = false)
    private String explanation;

    private String evidence;

    @Column(nullable = false)
    private String status; // PENDING, APPROVED, REJECTED

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Appeal() {}

    public Appeal(String id, String violationId, String explanation, String evidence) {
        this.id = id;
        this.violationId = violationId;
        this.explanation = explanation;
        this.evidence = evidence;
        this.status = "PENDING";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getViolationId() { return violationId; }
    public void setViolationId(String violationId) { this.violationId = violationId; }
    public String getExplanation() { return explanation; }
    public void setExplanation(String explanation) { this.explanation = explanation; }
    public String getEvidence() { return evidence; }
    public void setEvidence(String evidence) { this.evidence = evidence; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
