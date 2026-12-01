package com.vistara.ads.publisher;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "publisher_blocklists")
public class PublisherBlocklist {
    @Id
    private String id;

    @Column(name = "publisher_id", nullable = false)
    private String publisherId;

    @Column(name = "blocked_category")
    private String blockedCategory;

    @Column(name = "blocked_domain")
    private String blockedDomain;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public PublisherBlocklist() {}

    public PublisherBlocklist(String id, String publisherId, String blockedCategory, String blockedDomain) {
        this.id = id;
        this.publisherId = publisherId;
        this.blockedCategory = blockedCategory;
        this.blockedDomain = blockedDomain;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getPublisherId() { return publisherId; }
    public void setPublisherId(String publisherId) { this.publisherId = publisherId; }
    public String getBlockedCategory() { return blockedCategory; }
    public void setBlockedCategory(String blockedCategory) { this.blockedCategory = blockedCategory; }
    public String getBlockedDomain() { return blockedDomain; }
    public void setBlockedDomain(String blockedDomain) { this.blockedDomain = blockedDomain; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
