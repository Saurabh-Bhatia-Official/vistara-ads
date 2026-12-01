package com.vistara.ads.tracking;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "ad_requests")
public class AdRequest {
    @Id
    private String id;

    @Column(name = "placement_id", nullable = false)
    private String placementId;

    @Column(name = "ip_address")
    private String ipAddress;

    @Column(name = "user_agent")
    private String userAgent;

    private String country;
    private String device;

    @Column(nullable = false)
    private boolean filled;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public AdRequest() {}

    public AdRequest(String id, String placementId, String ipAddress, String userAgent, String country, String device, boolean filled) {
        this.id = id;
        this.placementId = placementId;
        this.ipAddress = ipAddress;
        this.userAgent = userAgent;
        this.country = country;
        this.device = device;
        this.filled = filled;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getPlacementId() { return placementId; }
    public void setPlacementId(String placementId) { this.placementId = placementId; }
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }
    public String getCountry() { return country; }
    public void setCountry(String country) { this.country = country; }
    public String getDevice() { return device; }
    public void setDevice(String device) { this.device = device; }
    public boolean isFilled() { return filled; }
    public void setFilled(boolean filled) { this.filled = filled; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
