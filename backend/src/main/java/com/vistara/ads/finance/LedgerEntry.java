package com.vistara.ads.finance;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "ledger_entries")
public class LedgerEntry {
    @Id
    private String id;

    @Column(name = "transaction_id", nullable = false)
    private String transactionId;

    @Column(name = "account_id", nullable = false)
    private String accountId;

    @Column(name = "entry_type", nullable = false)
    private String entryType; // DEBIT, CREDIT

    @Column(name = "amount_micros", nullable = false)
    private long amountMicros;

    @Column(name = "balance_after_micros", nullable = false)
    private long balanceAfterMicros;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public LedgerEntry() {}

    public LedgerEntry(String id, String transactionId, String accountId, String entryType, long amountMicros, long balanceAfterMicros) {
        this.id = id;
        this.transactionId = transactionId;
        this.accountId = accountId;
        this.entryType = entryType;
        this.amountMicros = amountMicros;
        this.balanceAfterMicros = balanceAfterMicros;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getTransactionId() { return transactionId; }
    public void setTransactionId(String transactionId) { this.transactionId = transactionId; }
    public String getAccountId() { return accountId; }
    public void setAccountId(String accountId) { this.accountId = accountId; }
    public String getEntryType() { return entryType; }
    public void setEntryType(String entryType) { this.entryType = entryType; }
    public long getAmountMicros() { return amountMicros; }
    public void setAmountMicros(long amountMicros) { this.amountMicros = amountMicros; }
    public long getBalanceAfterMicros() { return balanceAfterMicros; }
    public void setBalanceAfterMicros(long balanceAfterMicros) { this.balanceAfterMicros = balanceAfterMicros; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
