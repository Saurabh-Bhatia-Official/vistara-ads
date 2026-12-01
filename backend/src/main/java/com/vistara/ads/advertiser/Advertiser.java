package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "advertisers")
public class Advertiser {
    @Id
    private String id;

    @Column(name = "user_id", nullable = false)
    private String userId;

    @Column(name = "company_name")
    private String companyName;

    @Column(name = "billing_profile")
    private String billingProfile;

    @Column(name = "balance_micros", nullable = false)
    private long balanceMicros;

    @Column(name = "reserved_micros", nullable = false)
    private long reservedMicros;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Advertiser() {}

    public Advertiser(String id, String userId, String companyName) {
        this.id = id;
        this.userId = userId;
        this.companyName = companyName;
        this.balanceMicros = 0L;
        this.reservedMicros = 0L;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }
    public String getBillingProfile() { return billingProfile; }
    public void setBillingProfile(String billingProfile) { this.billingProfile = billingProfile; }
    public long getBalanceMicros() { return balanceMicros; }
    public void setBalanceMicros(long balanceMicros) { this.balanceMicros = balanceMicros; }
    public long getReservedMicros() { return reservedMicros; }
    public void setReservedMicros(long reservedMicros) { this.reservedMicros = reservedMicros; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
