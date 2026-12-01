package com.vistara.ads.finance;

import com.vistara.ads.admin.PlatformSetting;
import com.vistara.ads.admin.PlatformSettingRepository;
import com.vistara.ads.advertiser.Advertiser;
import com.vistara.ads.advertiser.AdvertiserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Optional;
import java.util.UUID;

@Service
public class DoubleEntryLedgerService {

    private final LedgerAccountRepository accountRepository;
    private final TransactionRepository transactionRepository;
    private final LedgerEntryRepository entryRepository;
    private final RevenueShareRuleRepository revShareRepository;
    private final AdvertiserRepository advertiserRepository;
    private final PlatformSettingRepository platformSettingRepository;

    public DoubleEntryLedgerService(
            LedgerAccountRepository accountRepository,
            TransactionRepository transactionRepository,
            LedgerEntryRepository entryRepository,
            RevenueShareRuleRepository revShareRepository,
            AdvertiserRepository advertiserRepository,
            PlatformSettingRepository platformSettingRepository) {
        this.accountRepository = accountRepository;
        this.transactionRepository = transactionRepository;
        this.entryRepository = entryRepository;
        this.revShareRepository = revShareRepository;
        this.advertiserRepository = advertiserRepository;
        this.platformSettingRepository = platformSettingRepository;
    }

    private LedgerAccount getAccount(String code) {
        return accountRepository.findByCode(code)
                .orElseThrow(() -> new IllegalStateException("Ledger account not found: " + code));
    }

    @Transactional
    public Transaction recordTopUp(Advertiser advertiser, long amountMicros, String idempotencyKey, String description) {
        if (idempotencyKey != null) {
            Optional<Transaction> existing = transactionRepository.findByIdempotencyKey(idempotencyKey);
            if (existing.isPresent()) {
                return existing.get();
            }
        }

        String txId = "tx_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Transaction tx = new Transaction(txId, idempotencyKey, "TOP_UP", description);
        transactionRepository.save(tx);

        LedgerAccount clearing = getAccount("PAYOUT_CLEARING");
        LedgerAccount advBalance = getAccount("ADVERTISER_BALANCE");

        // Debit clearing (asset up), Credit advertiser balance (liability up)
        clearing.setBalanceMicros(clearing.getBalanceMicros() + amountMicros);
        advBalance.setBalanceMicros(advBalance.getBalanceMicros() + amountMicros);
        accountRepository.save(clearing);
        accountRepository.save(advBalance);

        // Record double-entry postings
        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, clearing.getId(), "DEBIT", amountMicros, clearing.getBalanceMicros()));
        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, advBalance.getId(), "CREDIT", amountMicros, advBalance.getBalanceMicros()));

        // Update advertiser entity balance
        advertiser.setBalanceMicros(advertiser.getBalanceMicros() + amountMicros);
        advertiserRepository.save(advertiser);

        return tx;
    }

    @Transactional
    public SettlementResult settleEventSpend(Advertiser advertiser, long spendMicros, String idempotencyKey, String type, String desc) {
        if (idempotencyKey != null) {
            Optional<Transaction> existing = transactionRepository.findByIdempotencyKey(idempotencyKey);
            if (existing.isPresent()) {
                // Return cached calculation
                return calculateShares(spendMicros);
            }
        }

        SettlementResult result = calculateShares(spendMicros);

        String txId = "tx_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Transaction tx = new Transaction(txId, idempotencyKey, type, desc);
        transactionRepository.save(tx);

        LedgerAccount advBal = getAccount("ADVERTISER_BALANCE");
        LedgerAccount pubPending = getAccount("PUBLISHER_PENDING");
        LedgerAccount platRev = getAccount("PLATFORM_REVENUE");

        // Debit advertiser balance (liability decrease)
        advBal.setBalanceMicros(advBal.getBalanceMicros() - spendMicros);
        // Credit publisher pending (liability increase)
        pubPending.setBalanceMicros(pubPending.getBalanceMicros() + result.publisherShareMicros);
        // Credit platform revenue (revenue increase)
        platRev.setBalanceMicros(platRev.getBalanceMicros() + result.platformRevenueMicros);

        accountRepository.save(advBal);
        accountRepository.save(pubPending);
        accountRepository.save(platRev);

        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, advBal.getId(), "DEBIT", spendMicros, advBal.getBalanceMicros()));
        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, pubPending.getId(), "CREDIT", result.publisherShareMicros, pubPending.getBalanceMicros()));
        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, platRev.getId(), "CREDIT", result.platformRevenueMicros, platRev.getBalanceMicros()));

        // Update advertiser entity
        advertiser.setBalanceMicros(advertiser.getBalanceMicros() - spendMicros);
        advertiserRepository.save(advertiser);

        return result;
    }

    public SettlementResult calculateShares(long spendMicros) {
        BigDecimal pubPct = BigDecimal.valueOf(70.0);
        Optional<PlatformSetting> setting = platformSettingRepository.findById("default_pub_rev_share");
        if (setting.isPresent()) {
            try {
                pubPct = new BigDecimal(setting.get().getConfigValue().trim());
            } catch (Exception ignored) {}
        } else {
            Optional<RevenueShareRule> rule = revShareRepository.findFirstByIsActiveTrueOrderByEffectiveFromDesc();
            if (rule.isPresent()) {
                pubPct = rule.get().getPublisherPercentage();
            }
        }

        long pubShare = BigDecimal.valueOf(spendMicros)
                .multiply(pubPct)
                .divide(BigDecimal.valueOf(100.0), 0, RoundingMode.HALF_UP)
                .longValue();
        long platformRev = spendMicros - pubShare;

        return new SettlementResult(spendMicros, pubShare, platformRev);
    }

    @Transactional
    public ReconciliationResult reconcileAndFinalizeEarnings() {
        LedgerAccount pubPending = getAccount("PUBLISHER_PENDING");
        LedgerAccount pubAvailable = getAccount("PUBLISHER_AVAILABLE");

        long pendingAmount = pubPending.getBalanceMicros();
        if (pendingAmount <= 0) {
            return new ReconciliationResult(0L, 0L, pubAvailable.getBalanceMicros(), "No pending earnings to finalize");
        }

        // Debit publisher pending (clear pending hold), credit publisher available (unlocked for withdrawal)
        String txId = "tx_rec_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Transaction tx = new Transaction(txId, txId, "EARNINGS_FINALIZATION", "Reconciled and finalized validated publisher earnings");
        transactionRepository.save(tx);

        pubPending.setBalanceMicros(0L);
        pubAvailable.setBalanceMicros(pubAvailable.getBalanceMicros() + pendingAmount);

        accountRepository.save(pubPending);
        accountRepository.save(pubAvailable);

        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, pubPending.getId(), "DEBIT", pendingAmount, pubPending.getBalanceMicros()));
        entryRepository.save(new LedgerEntry("ent_" + UUID.randomUUID().toString().substring(0, 16),
                txId, pubAvailable.getId(), "CREDIT", pendingAmount, pubAvailable.getBalanceMicros()));

        return new ReconciliationResult(pendingAmount, 0L, pubAvailable.getBalanceMicros(), "Successfully finalized verified earnings");
    }

    public static class ReconciliationResult {
        public final long finalizedAmountMicros;
        public final long deductedFraudMicros;
        public final long newAvailableBalanceMicros;
        public final String status;

        public ReconciliationResult(long finalizedAmountMicros, long deductedFraudMicros, long newAvailableBalanceMicros, String status) {
            this.finalizedAmountMicros = finalizedAmountMicros;
            this.deductedFraudMicros = deductedFraudMicros;
            this.newAvailableBalanceMicros = newAvailableBalanceMicros;
            this.status = status;
        }
    }

    public static class SettlementResult {
        public final long totalSpendMicros;
        public final long publisherShareMicros;
        public final long platformRevenueMicros;

        public SettlementResult(long totalSpendMicros, long publisherShareMicros, long platformRevenueMicros) {
            this.totalSpendMicros = totalSpendMicros;
            this.publisherShareMicros = publisherShareMicros;
            this.platformRevenueMicros = platformRevenueMicros;
        }
    }
}
