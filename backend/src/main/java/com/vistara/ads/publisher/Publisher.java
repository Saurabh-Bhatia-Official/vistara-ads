package com.vistara.ads.publisher;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "publishers")
public class Publisher {
    @Id
    private String id;

    @Column(name = "user_id", nullable = false)
    private String userId;

    @Column(name = "company_name")
    private String companyName;

    @Column(name = "tax_id")
    private String taxId;

    @Column(name = "payment_details")
    private String paymentDetails;

    @Column(name = "api_token", unique = true, length = 128)
    private String apiToken;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Publisher() {}

    public Publisher(String id, String userId, String companyName) {
        this.id = id;
        this.userId = userId;
        this.companyName = companyName;
        this.apiToken = generateApiToken();
        this.createdAt = Instant.now();
    }

    public static String generateApiToken() {
        return "vst_pub_" + java.util.UUID.randomUUID().toString().replace("-", "") +
                Long.toHexString(System.currentTimeMillis()).substring(2);
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }
    public String getTaxId() { return taxId; }
    public void setTaxId(String taxId) { this.taxId = taxId; }
    public String getPaymentDetails() { return paymentDetails; }
    public void setPaymentDetails(String paymentDetails) { this.paymentDetails = paymentDetails; }
    public String getApiToken() { return apiToken; }
    public void setApiToken(String apiToken) { this.apiToken = apiToken; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
