package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "conversion_actions")
public class ConversionAction {
    @Id
    private String id;

    @Column(name = "advertiser_id", nullable = false)
    private String advertiserId;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String category; // PURCHASE, SIGNUP, LEAD, APP_INSTALL

    @Column(name = "postback_url")
    private String postbackUrl;

    @Column(name = "pixel_code")
    private String pixelCode;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public ConversionAction() {}

    public ConversionAction(String id, String advertiserId, String name, String category, String postbackUrl, String pixelCode) {
        this.id = id;
        this.advertiserId = advertiserId;
        this.name = name;
        this.category = category;
        this.postbackUrl = postbackUrl;
        this.pixelCode = pixelCode;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getAdvertiserId() { return advertiserId; }
    public void setAdvertiserId(String advertiserId) { this.advertiserId = advertiserId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public String getPostbackUrl() { return postbackUrl; }
    public void setPostbackUrl(String postbackUrl) { this.postbackUrl = postbackUrl; }
    public String getPixelCode() { return pixelCode; }
    public void setPixelCode(String pixelCode) { this.pixelCode = pixelCode; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
