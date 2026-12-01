package com.vistara.ads.publisher;

import com.vistara.ads.common.ApiResponse;
import com.vistara.ads.finance.*;
import com.vistara.ads.tracking.ClickRepository;
import com.vistara.ads.tracking.ImpressionRepository;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/publisher")
@Tag(name = "Publisher Finance", description = "Publisher earnings and withdrawal requests")
public class PublisherFinanceController {

    private final PublisherService publisherService;
    private final ImpressionRepository impressionRepository;
    private final ClickRepository clickRepository;
    private final LedgerAccountRepository accountRepository;
    private final PayoutRequestRepository payoutRequestRepository;

    public PublisherFinanceController(
            PublisherService publisherService,
            ImpressionRepository impressionRepository,
            ClickRepository clickRepository,
            LedgerAccountRepository accountRepository,
            PayoutRequestRepository payoutRequestRepository) {
        this.publisherService = publisherService;
        this.impressionRepository = impressionRepository;
        this.clickRepository = clickRepository;
        this.accountRepository = accountRepository;
        this.payoutRequestRepository = payoutRequestRepository;
    }

    private String getPublisherId(Authentication auth) {
        String userId = (String) auth.getPrincipal();
        return publisherService.getPublisherByUserId(userId).getId();
    }

    @GetMapping("/earnings")
    @Operation(summary = "Get publisher estimated and finalized earnings")
    public ResponseEntity<ApiResponse<EarningsSummaryDto>> getEarnings(Authentication auth) {
        String publisherId = getPublisherId(auth);
        List<Property> properties = publisherService.getProperties(publisherId);

        long totalEstimatedMicros = 0L;
        long totalImpressions = 0L;
        long totalClicks = 0L;

        for (Property prop : properties) {
            List<Placement> placements = publisherService.getPlacements(prop.getId());
            for (Placement plc : placements) {
                totalImpressions += impressionRepository.countByPlacementId(plc.getId());
                totalClicks += clickRepository.countByPlacementId(plc.getId());

                List<com.vistara.ads.tracking.Impression> imps = impressionRepository.findByPlacementId(plc.getId());
                for (var imp : imps) {
                    totalEstimatedMicros += imp.getPublisherShareMicros();
                }

                List<com.vistara.ads.tracking.Click> clks = clickRepository.findByPlacementId(plc.getId());
                for (var clk : clks) {
                    totalEstimatedMicros += clk.getPublisherShareMicros();
                }
            }
        }

        // Ledger finalized available
        long finalizedMicros = accountRepository.findByCode("PUBLISHER_AVAILABLE")
                .map(LedgerAccount::getBalanceMicros).orElse(0L);

        double ctr = totalImpressions > 0 ? ((double) totalClicks / totalImpressions) * 100.0 : 0.0;
        double rpm = totalImpressions > 0 ? ((double) totalEstimatedMicros / totalImpressions) * 1000.0 / 1_000_000.0 : 0.0;

        EarningsSummaryDto summary = new EarningsSummaryDto(
                totalEstimatedMicros,
                finalizedMicros,
                totalImpressions,
                totalClicks,
                ctr,
                rpm
        );

        return ResponseEntity.ok(ApiResponse.ok(summary));
    }

    @GetMapping("/withdrawals")
    @Operation(summary = "List publisher withdrawal requests")
    public ResponseEntity<ApiResponse<List<PayoutRequest>>> getWithdrawals(Authentication auth) {
        String publisherId = getPublisherId(auth);
        return ResponseEntity.ok(ApiResponse.ok(payoutRequestRepository.findByPublisherId(publisherId)));
    }

    @PostMapping("/withdrawals")
    @Operation(summary = "Request a payout/withdrawal")
    public ResponseEntity<ApiResponse<PayoutRequest>> requestWithdrawal(
            Authentication auth, @RequestParam("amountMicros") long amountMicros) {
        String publisherId = getPublisherId(auth);
        if (amountMicros < 100_000_000L) { // Min ₹100 threshold
            throw new IllegalArgumentException("Minimum withdrawal amount is 100 INR (100,000,000 micros)");
        }

        String id = "pay_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        PayoutRequest request = new PayoutRequest(id, publisherId, amountMicros);
        payoutRequestRepository.save(request);

        return ResponseEntity.ok(ApiResponse.ok("Withdrawal requested", request));
    }

    public static class EarningsSummaryDto {
        private long estimatedEarningsMicros;
        private long finalizedEarningsMicros;
        private long totalImpressions;
        private long totalClicks;
        private double ctr;
        private double rpm;

        public EarningsSummaryDto(long estimatedEarningsMicros, long finalizedEarningsMicros, long totalImpressions, long totalClicks, double ctr, double rpm) {
            this.estimatedEarningsMicros = estimatedEarningsMicros;
            this.finalizedEarningsMicros = finalizedEarningsMicros;
            this.totalImpressions = totalImpressions;
            this.totalClicks = totalClicks;
            this.ctr = ctr;
            this.rpm = rpm;
        }

        public long getEstimatedEarningsMicros() { return estimatedEarningsMicros; }
        public long getFinalizedEarningsMicros() { return finalizedEarningsMicros; }
        public long getTotalImpressions() { return totalImpressions; }
        public long getTotalClicks() { return totalClicks; }
        public double getCtr() { return ctr; }
        public double getRpm() { return rpm; }
    }
}
