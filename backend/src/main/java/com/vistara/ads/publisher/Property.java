package com.vistara.ads.publisher;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "properties")
public class Property {
    @Id
    private String id;

    @Column(name = "publisher_id", nullable = false)
    private String publisherId;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String type; // WEBSITE, APP

    @Column(name = "domain_or_bundle", nullable = false)
    private String domainOrBundle;

    @Column(name = "verification_token", nullable = false)
    private String verificationToken;

    @Column(name = "verification_status", nullable = false)
    private String verificationStatus; // PENDING, VERIFIED, REJECTED

    @Column(name = "verification_method")
    private String verificationMethod; // DNS_TXT, META_TAG, HOSTED_FILE, SDK_KEY

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Property() {}

    public Property(String id, String publisherId, String name, String type, String domainOrBundle) {
        this.id = id;
        this.publisherId = publisherId;
        this.name = name;
        this.type = type;
        this.domainOrBundle = domainOrBundle;
        this.verificationToken = "vistara-verify-" + UUID.randomUUID().toString().replace("-", "").substring(0, 20);
        this.verificationStatus = "PENDING";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getPublisherId() { return publisherId; }
    public void setPublisherId(String publisherId) { this.publisherId = publisherId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getDomainOrBundle() { return domainOrBundle; }
    public void setDomainOrBundle(String domainOrBundle) { this.domainOrBundle = domainOrBundle; }
    public String getVerificationToken() { return verificationToken; }
    public void setVerificationToken(String verificationToken) { this.verificationToken = verificationToken; }
    public String getVerificationStatus() { return verificationStatus; }
    public void setVerificationStatus(String verificationStatus) { this.verificationStatus = verificationStatus; }
    public String getVerificationMethod() { return verificationMethod; }
    public void setVerificationMethod(String verificationMethod) { this.verificationMethod = verificationMethod; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
