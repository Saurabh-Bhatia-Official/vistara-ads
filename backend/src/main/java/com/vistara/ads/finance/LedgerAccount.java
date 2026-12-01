package com.vistara.ads.finance;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "ledger_accounts")
public class LedgerAccount {
    @Id
    private String id;

    @Column(nullable = false, unique = true)
    private String code;

    @Column(nullable = false)
    private String name;

    @Column(name = "account_type", nullable = false)
    private String accountType; // ASSET, LIABILITY, EQUITY, REVENUE, EXPENSE

    @Column(name = "balance_micros", nullable = false)
    private long balanceMicros;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public LedgerAccount() {}

    public LedgerAccount(String id, String code, String name, String accountType, long balanceMicros) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.accountType = accountType;
        this.balanceMicros = balanceMicros;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getAccountType() { return accountType; }
    public void setAccountType(String accountType) { this.accountType = accountType; }
    public long getBalanceMicros() { return balanceMicros; }
    public void setBalanceMicros(long balanceMicros) { this.balanceMicros = balanceMicros; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
