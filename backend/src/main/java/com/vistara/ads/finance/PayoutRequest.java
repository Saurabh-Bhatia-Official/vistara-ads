package com.vistara.ads.finance;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "payout_requests")
public class PayoutRequest {
    @Id
    private String id;

    @Column(name = "publisher_id", nullable = false)
    private String publisherId;

    @Column(name = "amount_micros", nullable = false)
    private long amountMicros;

    @Column(nullable = false)
    private String status; // REQUESTED, UNDER_REVIEW, APPROVED, PROCESSING, PAID, REJECTED

    @Column(name = "payment_reference")
    private String paymentReference;

    private String notes;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    public PayoutRequest() {}

    public PayoutRequest(String id, String publisherId, long amountMicros) {
        this.id = id;
        this.publisherId = publisherId;
        this.amountMicros = amountMicros;
        this.status = "REQUESTED";
        this.createdAt = Instant.now();
        this.updatedAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getPublisherId() { return publisherId; }
    public void setPublisherId(String publisherId) { this.publisherId = publisherId; }
    public long getAmountMicros() { return amountMicros; }
    public void setAmountMicros(long amountMicros) { this.amountMicros = amountMicros; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getPaymentReference() { return paymentReference; }
    public void setPaymentReference(String paymentReference) { this.paymentReference = paymentReference; }
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
