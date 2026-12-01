package com.vistara.ads.admin;

import com.vistara.ads.advertiser.*;
import com.vistara.ads.common.ApiResponse;
import com.vistara.ads.finance.*;
import com.vistara.ads.fraud.FraudAlert;
import com.vistara.ads.fraud.FraudAlertRepository;
import com.vistara.ads.publisher.Property;
import com.vistara.ads.publisher.PropertyRepository;
import com.vistara.ads.publisher.PublisherRepository;
import com.vistara.ads.tracking.ImpressionRepository;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin")
@Tag(name = "Super Admin", description = "Administration, approvals, revenue share, and platform governance")
public class AdminController {

    private final PropertyRepository propertyRepository;
    private final CampaignRepository campaignRepository;
    private final CreativeRepository creativeRepository;
    private final PublisherRepository publisherRepository;
    private final AdvertiserRepository advertiserRepository;
    private final ImpressionRepository impressionRepository;
    private final RevenueShareRuleRepository revShareRepository;
    private final PayoutRequestRepository payoutRequestRepository;
    private final FraudAlertRepository fraudAlertRepository;
    private final LedgerAccountRepository accountRepository;
    private final LedgerEntryRepository entryRepository;
    private final com.vistara.ads.auth.UserRepository userRepository;
    private final com.vistara.ads.policy.AppealRepository appealRepository;
    private final com.vistara.ads.policy.ViolationRepository violationRepository;
    private final CategoryRepository categoryRepository;
    private final DoubleEntryLedgerService ledgerService;
    private final PlatformSettingRepository platformSettingRepository;

    private static final Map<String, Object> platformConfig = new java.util.concurrent.ConcurrentHashMap<>();

    static {
        platformConfig.put("platformName", "Vistara Ads Monetization Network");
        platformConfig.put("companyName", "Vistara Media Systems");
        platformConfig.put("primaryCurrency", "INR");
        platformConfig.put("minimumWithdrawalThresholdMicros", 100000000L); // ₹100
        platformConfig.put("defaultPublisherRevSharePercent", 70.0);
        platformConfig.put("defaultPlatformRevSharePercent", 30.0);
        platformConfig.put("supportedCountries", "IN,US,GB,AE,SG,CA,AU,DE");
        platformConfig.put("adQualityReviewEnabled", true);
        platformConfig.put("brandSafetyFilterEnabled", true);
        platformConfig.put("fraudVerificationGraceDays", 7);
    }

    public AdminController(
            PropertyRepository propertyRepository,
            CampaignRepository campaignRepository,
            CreativeRepository creativeRepository,
            PublisherRepository publisherRepository,
            AdvertiserRepository advertiserRepository,
            ImpressionRepository impressionRepository,
            RevenueShareRuleRepository revShareRepository,
            PayoutRequestRepository payoutRequestRepository,
            FraudAlertRepository fraudAlertRepository,
            LedgerAccountRepository accountRepository,
            LedgerEntryRepository entryRepository,
            com.vistara.ads.auth.UserRepository userRepository,
            com.vistara.ads.policy.AppealRepository appealRepository,
            com.vistara.ads.policy.ViolationRepository violationRepository,
            CategoryRepository categoryRepository,
            DoubleEntryLedgerService ledgerService,
            PlatformSettingRepository platformSettingRepository) {
        this.propertyRepository = propertyRepository;
        this.campaignRepository = campaignRepository;
        this.creativeRepository = creativeRepository;
        this.publisherRepository = publisherRepository;
        this.advertiserRepository = advertiserRepository;
        this.impressionRepository = impressionRepository;
        this.revShareRepository = revShareRepository;
        this.payoutRequestRepository = payoutRequestRepository;
        this.fraudAlertRepository = fraudAlertRepository;
        this.accountRepository = accountRepository;
        this.entryRepository = entryRepository;
        this.userRepository = userRepository;
        this.appealRepository = appealRepository;
        this.violationRepository = violationRepository;
        this.categoryRepository = categoryRepository;
        this.ledgerService = ledgerService;
        this.platformSettingRepository = platformSettingRepository;
    }

    @jakarta.annotation.PostConstruct
    public void initConfigFromDb() {
        platformSettingRepository.findById("default_pub_rev_share").ifPresent(s -> {
            try {
                platformConfig.put("defaultPublisherRevSharePercent", Double.parseDouble(s.getConfigValue()));
            } catch (Exception ignored) {}
        });
        platformSettingRepository.findById("default_plat_rev_share").ifPresent(s -> {
            try {
                platformConfig.put("defaultPlatformRevSharePercent", Double.parseDouble(s.getConfigValue()));
            } catch (Exception ignored) {}
        });
        platformSettingRepository.findById("platform_name").ifPresent(s -> platformConfig.put("platformName", s.getConfigValue()));
        platformSettingRepository.findById("company_name").ifPresent(s -> platformConfig.put("companyName", s.getConfigValue()));
        platformSettingRepository.findById("min_payout_threshold_micros").ifPresent(s -> {
            try {
                platformConfig.put("minimumWithdrawalThresholdMicros", Long.parseLong(s.getConfigValue()));
            } catch (Exception ignored) {}
        });
    }

    @GetMapping("/platform/overview")
    @Operation(summary = "Platform-wide summary metrics")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getOverview() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("publishersCount", publisherRepository.count());
        stats.put("advertisersCount", advertiserRepository.count());
        stats.put("activeCampaignsCount", campaignRepository.findByStatus("ACTIVE").size());
        stats.put("totalImpressions", impressionRepository.count());
        stats.put("platformRevenueMicros", accountRepository.findByCode("PLATFORM_REVENUE")
                .map(LedgerAccount::getBalanceMicros).orElse(0L));
        stats.put("pendingPayoutsCount", payoutRequestRepository.findByStatus("REQUESTED").size());
        stats.put("openFraudAlertsCount", fraudAlertRepository.findByStatus("OPEN").size());

        return ResponseEntity.ok(ApiResponse.ok(stats));
    }

    // --- Review Queues ---

    @GetMapping("/review/properties")
    @Operation(summary = "Properties awaiting review")
    public ResponseEntity<ApiResponse<List<Property>>> getPendingProperties() {
        return ResponseEntity.ok(ApiResponse.ok(propertyRepository.findAll()));
    }

    @PostMapping("/review/properties/{id}/decision")
    @Operation(summary = "Approve or reject a property")
    public ResponseEntity<ApiResponse<Property>> decideProperty(
            @PathVariable("id") String id, @RequestParam("approved") boolean approved) {
        Property property = propertyRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Property not found: " + id));
        property.setVerificationStatus(approved ? "VERIFIED" : "REJECTED");
        return ResponseEntity.ok(ApiResponse.ok(propertyRepository.save(property)));
    }

    @GetMapping("/review/campaigns")
    @Operation(summary = "Campaigns awaiting review")
    public ResponseEntity<ApiResponse<List<Campaign>>> getCampaigns() {
        return ResponseEntity.ok(ApiResponse.ok(campaignRepository.findAll()));
    }

    @PostMapping("/review/campaigns/{id}/decision")
    @Operation(summary = "Approve or reject a campaign")
    public ResponseEntity<ApiResponse<Campaign>> decideCampaign(
            @PathVariable("id") String id, @RequestParam("approved") boolean approved) {
        Campaign campaign = campaignRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Campaign not found: " + id));
        campaign.setStatus(approved ? "ACTIVE" : "REJECTED");
        return ResponseEntity.ok(ApiResponse.ok(campaignRepository.save(campaign)));
    }

    // --- Revenue Share & Finance ---

    @GetMapping("/revenue-share-rules")
    @Operation(summary = "List revenue share rules")
    public ResponseEntity<ApiResponse<List<RevenueShareRule>>> getRevShareRules() {
        return ResponseEntity.ok(ApiResponse.ok(revShareRepository.findAll()));
    }

    @PostMapping("/revenue-share-rules")
    @Operation(summary = "Set new active revenue share rule")
    @Transactional
    public ResponseEntity<ApiResponse<RevenueShareRule>> setRevShareRule(
            @RequestParam("publisherPercentage") BigDecimal publisherPercentage,
            @RequestParam("platformPercentage") BigDecimal platformPercentage) {
        // Deactivate old rules
        List<RevenueShareRule> existing = revShareRepository.findAll();
        existing.forEach(r -> r.setActive(false));
        revShareRepository.saveAll(existing);

        String id = "rule_" + UUID.randomUUID().toString().substring(0, 16);
        RevenueShareRule newRule = new RevenueShareRule(id, publisherPercentage, platformPercentage, true);
        return ResponseEntity.ok(ApiResponse.ok("Rule updated", revShareRepository.save(newRule)));
    }

    @GetMapping("/payouts")
    @Operation(summary = "List payout requests")
    public ResponseEntity<ApiResponse<List<PayoutRequest>>> getPayouts() {
        return ResponseEntity.ok(ApiResponse.ok(payoutRequestRepository.findAll()));
    }

    @PostMapping("/payouts/{id}/approve")
    @Operation(summary = "Approve a payout request")
    public ResponseEntity<ApiResponse<PayoutRequest>> approvePayout(@PathVariable("id") String id) {
        PayoutRequest request = payoutRequestRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Payout request not found: " + id));
        request.setStatus("APPROVED");
        request.setUpdatedAt(Instant.now());
        return ResponseEntity.ok(ApiResponse.ok("Payout approved", payoutRequestRepository.save(request)));
    }

    @PostMapping("/payouts/{id}/mark-paid")
    @Operation(summary = "Mark payout as paid with bank reference")
    public ResponseEntity<ApiResponse<PayoutRequest>> markPaid(
            @PathVariable("id") String id, @RequestParam("reference") String reference) {
        PayoutRequest request = payoutRequestRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Payout request not found: " + id));
        request.setStatus("PAID");
        request.setPaymentReference(reference);
        request.setUpdatedAt(Instant.now());
        return ResponseEntity.ok(ApiResponse.ok("Payout marked as paid", payoutRequestRepository.save(request)));
    }

    @GetMapping("/ledger/reconciliation")
    @Operation(summary = "Verify double-entry ledger debit/credit reconciliation")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getLedgerReconciliation() {
        List<LedgerEntry> allEntries = entryRepository.findAll();
        long totalDebits = 0L;
        long totalCredits = 0L;

        for (LedgerEntry e : allEntries) {
            if ("DEBIT".equalsIgnoreCase(e.getEntryType())) {
                totalDebits += e.getAmountMicros();
            } else if ("CREDIT".equalsIgnoreCase(e.getEntryType())) {
                totalCredits += e.getAmountMicros();
            }
        }

        Map<String, Object> res = new HashMap<>();
        res.put("totalDebitsMicros", totalDebits);
        res.put("totalCreditsMicros", totalCredits);
        res.put("isBalanced", totalDebits == totalCredits);
        res.put("varianceMicros", Math.abs(totalDebits - totalCredits));
        res.put("totalEntriesCount", allEntries.size());

        return ResponseEntity.ok(ApiResponse.ok("Ledger status", res));
    }

    // --- Fraud Alerts ---

    @GetMapping("/fraud/alerts")
    @Operation(summary = "List fraud alerts")
    public ResponseEntity<ApiResponse<List<FraudAlert>>> getFraudAlerts() {
        return ResponseEntity.ok(ApiResponse.ok(fraudAlertRepository.findAll()));
    }

    @PostMapping("/fraud/alerts/{id}/resolve")
    @Operation(summary = "Resolve a fraud alert")
    public ResponseEntity<ApiResponse<FraudAlert>> resolveFraudAlert(@PathVariable("id") String id) {
        FraudAlert alert = fraudAlertRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Alert not found: " + id));
        alert.setStatus("RESOLVED");
        return ResponseEntity.ok(ApiResponse.ok("Alert resolved", fraudAlertRepository.save(alert)));
    }

    // --- User Governance ---

    @GetMapping("/users")
    @Operation(summary = "List all platform users (publishers, advertisers, staff)")
    public ResponseEntity<ApiResponse<List<com.vistara.ads.auth.User>>> getAllUsers() {
        return ResponseEntity.ok(ApiResponse.ok(userRepository.findAll()));
    }

    @PostMapping("/users/{id}/suspend")
    @Operation(summary = "Suspend user account")
    public ResponseEntity<ApiResponse<com.vistara.ads.auth.User>> suspendUser(@PathVariable("id") String id) {
        var user = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("User not found: " + id));
        user.setStatus("SUSPENDED");
        return ResponseEntity.ok(ApiResponse.ok("User suspended", userRepository.save(user)));
    }

    @PostMapping("/users/{id}/restore")
    @Operation(summary = "Restore suspended user account")
    public ResponseEntity<ApiResponse<com.vistara.ads.auth.User>> restoreUser(@PathVariable("id") String id) {
        var user = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("User not found: " + id));
        user.setStatus("ACTIVE");
        return ResponseEntity.ok(ApiResponse.ok("User restored", userRepository.save(user)));
    }

    // --- Appeals Queue ---

    @GetMapping("/appeals")
    @Operation(summary = "List policy appeals")
    public ResponseEntity<ApiResponse<List<com.vistara.ads.policy.Appeal>>> getAppeals() {
        return ResponseEntity.ok(ApiResponse.ok(appealRepository.findAll()));
    }

    @PostMapping("/appeals/{id}/decision")
    @Operation(summary = "Approve or reject a policy appeal")
    public ResponseEntity<ApiResponse<com.vistara.ads.policy.Appeal>> decideAppeal(
            @PathVariable("id") String id, @RequestParam("approved") boolean approved) {
        var appeal = appealRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Appeal not found: " + id));
        appeal.setStatus(approved ? "APPROVED" : "REJECTED");
        return ResponseEntity.ok(ApiResponse.ok("Appeal decision recorded", appealRepository.save(appeal)));
    }

    // --- Taxonomy & Categories ---

    @GetMapping("/categories")
    @Operation(summary = "List marketplace categories and prohibited items")
    public ResponseEntity<ApiResponse<List<Category>>> getCategories() {
        return ResponseEntity.ok(ApiResponse.ok(categoryRepository.findAll()));
    }

    @PostMapping("/categories")
    @Operation(summary = "Create a category or prohibited item")
    public ResponseEntity<ApiResponse<Category>> createCategory(
            @RequestParam("name") String name,
            @RequestParam(value = "description", required = false) String description,
            @RequestParam(value = "isProhibited", defaultValue = "false") boolean isProhibited) {
        String id = "cat_" + java.util.UUID.randomUUID().toString().substring(0, 16);
        Category cat = new Category(id, name, description, isProhibited);
        return ResponseEntity.ok(ApiResponse.ok("Category created", categoryRepository.save(cat)));
    }

    // --- Creative Ad Quality Review ---

    @GetMapping("/review/creatives")
    @Operation(summary = "Review queue for advertiser creatives")
    public ResponseEntity<ApiResponse<List<Creative>>> getCreativesQueue() {
        return ResponseEntity.ok(ApiResponse.ok(creativeRepository.findAll()));
    }

    @PostMapping("/review/creatives/{id}/decision")
    @Operation(summary = "Approve or reject creative with ad quality and policy check")
    public ResponseEntity<ApiResponse<Creative>> decideCreative(
            @PathVariable("id") String id,
            @RequestParam("approved") boolean approved,
            @RequestParam(value = "rejectionReason", required = false) String rejectionReason) {
        Creative creative = creativeRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Creative not found: " + id));
        creative.setStatus(approved ? "APPROVED" : "REJECTED");
        return ResponseEntity.ok(ApiResponse.ok(
                approved ? "Creative approved" : "Creative rejected: " + (rejectionReason != null ? rejectionReason : "Policy violation"),
                creativeRepository.save(creative)));
    }

    // --- Non-Automatic Billability & Earnings Reconciliation ---

    @PostMapping("/finance/finalize-earnings")
    @Operation(summary = "Reconcile, validate and finalize publisher earnings into withdrawable balance")
    public ResponseEntity<ApiResponse<DoubleEntryLedgerService.ReconciliationResult>> finalizeEarnings() {
        DoubleEntryLedgerService.ReconciliationResult result = ledgerService.reconcileAndFinalizeEarnings();
        return ResponseEntity.ok(ApiResponse.ok("Earnings reconciliation completed", result));
    }

    // --- Platform Configuration ---

    @GetMapping("/config")
    @Operation(summary = "Get platform system configuration")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getPlatformConfig() {
        return ResponseEntity.ok(ApiResponse.ok(platformConfig));
    }

    @PostMapping("/config")
    @Operation(summary = "Update platform system configuration")
    public ResponseEntity<ApiResponse<Map<String, Object>>> updatePlatformConfig(
            @RequestBody Map<String, Object> updates) {
        platformConfig.putAll(updates);

        if (updates.containsKey("defaultPublisherRevSharePercent")) {
            String pubVal = String.valueOf(updates.get("defaultPublisherRevSharePercent"));
            platformSettingRepository.save(new PlatformSetting("default_pub_rev_share", pubVal, "Default Publisher Revenue Share Percentage"));
            try {
                double pubDbl = Double.parseDouble(pubVal);
                double platDbl = Math.max(0.0, 100.0 - pubDbl);
                platformConfig.put("defaultPlatformRevSharePercent", platDbl);
                platformSettingRepository.save(new PlatformSetting("default_plat_rev_share", String.valueOf(platDbl), "Default Platform Commission Percentage"));
            } catch (Exception ignored) {}
        } else if (updates.containsKey("defaultPlatformRevSharePercent")) {
            String platVal = String.valueOf(updates.get("defaultPlatformRevSharePercent"));
            platformSettingRepository.save(new PlatformSetting("default_plat_rev_share", platVal, "Default Platform Commission Percentage"));
            try {
                double platDbl = Double.parseDouble(platVal);
                double pubDbl = Math.max(0.0, 100.0 - platDbl);
                platformConfig.put("defaultPublisherRevSharePercent", pubDbl);
                platformSettingRepository.save(new PlatformSetting("default_pub_rev_share", String.valueOf(pubDbl), "Default Publisher Revenue Share Percentage"));
            } catch (Exception ignored) {}
        }

        if (updates.containsKey("platformName")) {
            platformSettingRepository.save(new PlatformSetting("platform_name", String.valueOf(updates.get("platformName")), "Platform Brand Name"));
        }
        if (updates.containsKey("companyName")) {
            platformSettingRepository.save(new PlatformSetting("company_name", String.valueOf(updates.get("companyName")), "Platform Operating Entity"));
        }
        if (updates.containsKey("minimumWithdrawalThresholdMicros")) {
            platformSettingRepository.save(new PlatformSetting("min_payout_threshold_micros", String.valueOf(updates.get("minimumWithdrawalThresholdMicros")), "Minimum Publisher Payout in Micros"));
        }

        return ResponseEntity.ok(ApiResponse.ok("Configuration updated and saved to database", platformConfig));
    }
}
