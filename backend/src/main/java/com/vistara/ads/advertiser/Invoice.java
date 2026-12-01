package com.vistara.ads.advertiser;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "invoices")
public class Invoice {
    @Id
    private String id;

    @Column(name = "advertiser_id", nullable = false)
    private String advertiserId;

    @Column(name = "invoice_number", nullable = false, unique = true)
    private String invoiceNumber;

    @Column(name = "amount_micros", nullable = false)
    private long amountMicros;

    @Column(name = "tax_micros", nullable = false)
    private long taxMicros;

    @Column(name = "total_micros", nullable = false)
    private long totalMicros;

    @Column(nullable = false)
    private String status; // PAID, ISSUED, VOID

    @Column(nullable = false)
    private String period;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Invoice() {}

    public Invoice(String id, String advertiserId, String invoiceNumber, long amountMicros, long taxMicros, String period) {
        this.id = id;
        this.advertiserId = advertiserId;
        this.invoiceNumber = invoiceNumber;
        this.amountMicros = amountMicros;
        this.taxMicros = taxMicros;
        this.totalMicros = amountMicros + taxMicros;
        this.status = "PAID";
        this.period = period;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getAdvertiserId() { return advertiserId; }
    public void setAdvertiserId(String advertiserId) { this.advertiserId = advertiserId; }
    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }
    public long getAmountMicros() { return amountMicros; }
    public void setAmountMicros(long amountMicros) { this.amountMicros = amountMicros; }
    public long getTaxMicros() { return taxMicros; }
    public void setTaxMicros(long taxMicros) { this.taxMicros = taxMicros; }
    public long getTotalMicros() { return totalMicros; }
    public void setTotalMicros(long totalMicros) { this.totalMicros = totalMicros; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getPeriod() { return period; }
    public void setPeriod(String period) { this.period = period; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
