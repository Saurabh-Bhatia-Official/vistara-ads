package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "creatives")
public class Creative {
    @Id
    private String id;

    @Column(name = "campaign_id", nullable = false)
    private String campaignId;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String format; // BANNER, NATIVE, INTERSTITIAL

    @Column(nullable = false)
    private int width;

    @Column(nullable = false)
    private int height;

    @Column(name = "image_url")
    private String imageUrl;

    private String title;

    private String description;

    @Column(name = "landing_url", nullable = false)
    private String landingUrl;

    @Column(nullable = false)
    private String status; // PENDING_REVIEW, APPROVED, REJECTED

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Creative() {}

    public Creative(
            String id, String campaignId, String name, String format,
            int width, int height, String imageUrl, String title,
            String description, String landingUrl) {
        this.id = id;
        this.campaignId = campaignId;
        this.name = name;
        this.format = format;
        this.width = width;
        this.height = height;
        this.imageUrl = imageUrl;
        this.title = title;
        this.description = description;
        this.landingUrl = landingUrl;
        this.status = "APPROVED"; // Auto-approve or PENDING_REVIEW
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getCampaignId() { return campaignId; }
    public void setCampaignId(String campaignId) { this.campaignId = campaignId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getFormat() { return format; }
    public void setFormat(String format) { this.format = format; }
    public int getWidth() { return width; }
    public void setWidth(int width) { this.width = width; }
    public int getHeight() { return height; }
    public void setHeight(int height) { this.height = height; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getLandingUrl() { return landingUrl; }
    public void setLandingUrl(String landingUrl) { this.landingUrl = landingUrl; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
