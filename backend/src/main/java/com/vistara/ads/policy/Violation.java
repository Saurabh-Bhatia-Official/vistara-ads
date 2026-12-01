package com.vistara.ads.policy;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "violations")
public class Violation {
    @Id
    private String id;

    @Column(name = "user_id", nullable = false)
    private String userId;

    @Column(name = "policy_name", nullable = false)
    private String policyName;

    @Column(nullable = false)
    private String reason;

    @Column(nullable = false)
    private String severity; // WARNING, RESTRICTION, SUSPENSION

    @Column(nullable = false)
    private String status; // OPEN, APPEALED, RESOLVED

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Violation() {}

    public Violation(String id, String userId, String policyName, String reason, String severity) {
        this.id = id;
        this.userId = userId;
        this.policyName = policyName;
        this.reason = reason;
        this.severity = severity;
        this.status = "OPEN";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public String getPolicyName() { return policyName; }
    public void setPolicyName(String policyName) { this.policyName = policyName; }
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    public String getSeverity() { return severity; }
    public void setSeverity(String severity) { this.severity = severity; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
