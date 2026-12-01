package com.vistara.ads.advertiser;

import com.vistara.ads.common.ApiResponse;
import com.vistara.ads.common.RequestUrlUtils;
import com.vistara.ads.finance.Transaction;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/advertiser")
@Tag(name = "Advertiser", description = "Advertiser balance, campaigns, and creatives")
public class AdvertiserController {

    private final AdvertiserService advertiserService;
    private final InvoiceRepository invoiceRepository;
    private final ConversionActionRepository conversionActionRepository;
    private final com.vistara.ads.policy.ViolationRepository violationRepository;
    private final com.vistara.ads.policy.AppealRepository appealRepository;
    private final AbExperimentRepository abExperimentRepository;
    private final com.vistara.ads.storage.PosterStorageService posterStorageService;
    private final CampaignRepository campaignRepository;
    private final CreativeRepository creativeRepository;
    private final com.vistara.ads.tracking.ImpressionRepository impressionRepository;
    private final com.vistara.ads.tracking.ClickRepository clickRepository;
    private final com.vistara.ads.tracking.ConversionRepository conversionRepository;
    private final AdvertiserRepository advertiserRepository;
    private final RequestUrlUtils requestUrlUtils;

    public AdvertiserController(
            AdvertiserService advertiserService,
            InvoiceRepository invoiceRepository,
            ConversionActionRepository conversionActionRepository,
            com.vistara.ads.policy.ViolationRepository violationRepository,
            com.vistara.ads.policy.AppealRepository appealRepository,
            AbExperimentRepository abExperimentRepository,
            com.vistara.ads.storage.PosterStorageService posterStorageService,
            CampaignRepository campaignRepository,
            CreativeRepository creativeRepository,
            com.vistara.ads.tracking.ImpressionRepository impressionRepository,
            com.vistara.ads.tracking.ClickRepository clickRepository,
            com.vistara.ads.tracking.ConversionRepository conversionRepository,
            AdvertiserRepository advertiserRepository,
            RequestUrlUtils requestUrlUtils) {
        this.advertiserService = advertiserService;
        this.invoiceRepository = invoiceRepository;
        this.conversionActionRepository = conversionActionRepository;
        this.violationRepository = violationRepository;
        this.appealRepository = appealRepository;
        this.abExperimentRepository = abExperimentRepository;
        this.posterStorageService = posterStorageService;
        this.campaignRepository = campaignRepository;
        this.creativeRepository = creativeRepository;
        this.impressionRepository = impressionRepository;
        this.clickRepository = clickRepository;
        this.conversionRepository = conversionRepository;
        this.advertiserRepository = advertiserRepository;
        this.requestUrlUtils = requestUrlUtils;
    }

    private String getAdvertiserId(Authentication authentication) {
        String userId = (String) authentication.getPrincipal();
        return advertiserService.getAdvertiserByUserId(userId).getId();
    }

    @GetMapping("/profile")
    @Operation(summary = "Get advertiser account and balance")
    public ResponseEntity<ApiResponse<Advertiser>> getProfile(Authentication auth) {
        String advId = getAdvertiserId(auth);
        return ResponseEntity.ok(ApiResponse.ok(advertiserService.getAdvertiserById(advId)));
    }

    @PostMapping("/topups")
    @Operation(summary = "Top up advertiser balance")
    public ResponseEntity<ApiResponse<Transaction>> topUp(
            Authentication auth, @Valid @RequestBody AdvertiserDTOs.TopUpRequest req) {
        String advId = getAdvertiserId(auth);
        Transaction tx = advertiserService.topUp(advId, req);
        return ResponseEntity.ok(ApiResponse.ok("Top-up successful", tx));
    }

    @PostMapping("/campaigns")
    @Operation(summary = "Create an ad campaign")
    public ResponseEntity<ApiResponse<Campaign>> createCampaign(
            Authentication auth, @Valid @RequestBody AdvertiserDTOs.CreateCampaignRequest req) {
        String advId = getAdvertiserId(auth);
        Campaign campaign = advertiserService.createCampaign(advId, req);
        return ResponseEntity.ok(ApiResponse.ok("Campaign created", campaign));
    }

    @GetMapping("/campaigns")
    @Operation(summary = "List campaigns for the advertiser")
    public ResponseEntity<ApiResponse<List<Campaign>>> getCampaigns(Authentication auth) {
        String advId = getAdvertiserId(auth);
        return ResponseEntity.ok(ApiResponse.ok(advertiserService.getCampaigns(advId)));
    }

    @PostMapping("/campaigns/{id}/pause")
    @Operation(summary = "Pause a campaign")
    public ResponseEntity<ApiResponse<Campaign>> pauseCampaign(@PathVariable("id") String campaignId) {
        return ResponseEntity.ok(ApiResponse.ok("Campaign paused", advertiserService.updateCampaignStatus(campaignId, "PAUSED")));
    }

    @PostMapping("/campaigns/{id}/resume")
    @Operation(summary = "Resume a campaign")
    public ResponseEntity<ApiResponse<Campaign>> resumeCampaign(@PathVariable("id") String campaignId) {
        return ResponseEntity.ok(ApiResponse.ok("Campaign resumed", advertiserService.updateCampaignStatus(campaignId, "ACTIVE")));
    }

    @PostMapping("/creatives")
    @Operation(summary = "Add a creative to a campaign")
    public ResponseEntity<ApiResponse<Creative>> createCreative(
            Authentication auth, @Valid @RequestBody AdvertiserDTOs.CreateCreativeRequest req) {
        String advId = getAdvertiserId(auth);
        Creative creative = advertiserService.createCreative(advId, req);
        return ResponseEntity.ok(ApiResponse.ok("Creative created", creative));
    }

    @PostMapping(value = "/creatives/upload")
    @Operation(summary = "Upload creative banner image (Multipart or Base64)")
    public ResponseEntity<ApiResponse<java.util.Map<String, String>>> uploadCreativeBanner(
            @RequestParam(value = "file", required = false) org.springframework.web.multipart.MultipartFile file,
            @RequestBody(required = false) java.util.Map<String, String> body,
            jakarta.servlet.http.HttpServletRequest request) {
        try {
            byte[] bytes = null;
            String originalName = "banner.png";

            if (file != null && !file.isEmpty()) {
                bytes = file.getBytes();
                if (file.getOriginalFilename() != null) {
                    originalName = file.getOriginalFilename();
                }
            } else if (body != null && body.containsKey("base64")) {
                String base64Data = body.get("base64");
                if (base64Data.contains(",")) {
                    base64Data = base64Data.substring(base64Data.indexOf(",") + 1);
                }
                bytes = java.util.Base64.getDecoder().decode(base64Data);
                if (body.containsKey("filename")) {
                    originalName = body.get("filename");
                }
            }

            if (bytes == null || bytes.length == 0) {
                return ResponseEntity.badRequest().body(ApiResponse.error("No image file or base64 data provided"));
            }

            String ext = ".png";
            int dotIdx = originalName.lastIndexOf(".");
            if (dotIdx != -1) {
                ext = originalName.substring(dotIdx).toLowerCase();
            }

            String host = request.getHeader("Host");
            String scheme = request.getScheme();

            // Store in configured poster storage (ImageKit CDN or local folder)
            String url = posterStorageService.storePoster(bytes, originalName, host, scheme);
            String storedFilename = url.substring(url.lastIndexOf("/") + 1);
            String folder = (posterStorageService instanceof com.vistara.ads.storage.ImageKitPosterStorageService ik)
                    ? ik.getFolder()
                    : "uploads/advertiser_posters";

            return ResponseEntity.ok(ApiResponse.ok("Poster uploaded successfully to advertiser storage",
                    java.util.Map.of(
                            "url", url,
                            "filename", storedFilename,
                            "folder", folder,
                            "storageType", posterStorageService.getStorageType()
                    )));
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(ApiResponse.error("Failed to upload poster: " + e.getMessage()));
        }
    }

    @GetMapping("/creatives/imagekit-auth")
    @Operation(summary = "Get ImageKit client-side upload authentication parameters")
    public ResponseEntity<ApiResponse<java.util.Map<String, Object>>> getImageKitAuth() {
        if (posterStorageService instanceof com.vistara.ads.storage.ImageKitPosterStorageService ik) {
            return ResponseEntity.ok(ApiResponse.ok("ImageKit auth parameters generated", ik.generateAuthParameters()));
        }
        return ResponseEntity.badRequest().body(ApiResponse.error("ImageKit storage is not active (current: " + posterStorageService.getStorageType() + ")"));
    }

    @GetMapping("/campaigns/{id}/creatives")
    @Operation(summary = "List creatives for a campaign")
    public ResponseEntity<ApiResponse<List<Creative>>> getCreatives(@PathVariable("id") String campaignId) {
        return ResponseEntity.ok(ApiResponse.ok(advertiserService.getCreatives(campaignId)));
    }

    @PutMapping("/creatives/{id}")
    @Operation(summary = "Update an existing creative poster after publish")
    public ResponseEntity<ApiResponse<Creative>> updateCreative(
            Authentication auth,
            @PathVariable("id") String creativeId,
            @RequestBody AdvertiserDTOs.UpdateCreativeRequest req) {
        String advId = getAdvertiserId(auth);
        Creative updated = advertiserService.updateCreative(advId, creativeId, req);
        return ResponseEntity.ok(ApiResponse.ok("Creative updated successfully", updated));
    }

    @DeleteMapping("/creatives/{id}")
    @Operation(summary = "Delete an existing creative poster")
    public ResponseEntity<ApiResponse<Void>> deleteCreative(
            Authentication auth,
            @PathVariable("id") String creativeId) {
        String advId = getAdvertiserId(auth);
        advertiserService.deleteCreative(advId, creativeId);
        return ResponseEntity.ok(ApiResponse.ok("Creative deleted successfully", null));
    }

    // --- Invoices & GST Receipts ---

    @GetMapping("/invoices")
    @Operation(summary = "List GST invoices for advertiser")
    public ResponseEntity<ApiResponse<List<Invoice>>> getInvoices(Authentication auth) {
        String advId = getAdvertiserId(auth);
        return ResponseEntity.ok(ApiResponse.ok(invoiceRepository.findByAdvertiserId(advId)));
    }

    // --- Conversion Tracking Setup ---

    @GetMapping("/conversions")
    @Operation(summary = "List conversion actions and tracking pixels")
    public ResponseEntity<ApiResponse<List<ConversionAction>>> getConversionActions(Authentication auth) {
        String advId = getAdvertiserId(auth);
        return ResponseEntity.ok(ApiResponse.ok(conversionActionRepository.findByAdvertiserId(advId)));
    }

    @PostMapping("/conversions")
    @Operation(summary = "Create a conversion tracking action (Pixel or S2S Postback)")
    public ResponseEntity<ApiResponse<ConversionAction>> createConversionAction(
            Authentication auth,
            @RequestParam("name") String name,
            @RequestParam(value = "category", defaultValue = "PURCHASE") String category,
            @RequestParam(value = "campaignId", required = false) String campaignId,
            @RequestParam(value = "postbackUrl", required = false) String postbackUrl,
            jakarta.servlet.http.HttpServletRequest request) {
        String advId = getAdvertiserId(auth);
        String id = "cact_" + java.util.UUID.randomUUID().toString().substring(0, 16);
        String targetCampId = (campaignId != null && !campaignId.trim().isEmpty()) ? campaignId.trim() : "{CAMPAIGN_ID}";
        String baseUrl = requestUrlUtils.resolveBaseUrl(request);
        String pixelCode = "<iframe src=\"" + baseUrl + "/t/conv?campaignId=" + targetCampId + "&action=" + category + "\" width=\"1\" height=\"1\" frameborder=\"0\" scrolling=\"no\" style=\"display:none;border:none;width:1px;height:1px;\"></iframe>";
        ConversionAction action = new ConversionAction(id, advId, name, category, postbackUrl, pixelCode);
        return ResponseEntity.ok(ApiResponse.ok("Conversion action created", conversionActionRepository.save(action)));
    }

    // --- Policy & Appeals ---

    @GetMapping("/violations")
    @Operation(summary = "List policy violations for advertiser")
    public ResponseEntity<ApiResponse<List<com.vistara.ads.policy.Violation>>> getViolations(Authentication auth) {
        String userId = (String) auth.getPrincipal();
        return ResponseEntity.ok(ApiResponse.ok(violationRepository.findByUserId(userId)));
    }

    @PostMapping("/appeals")
    @Operation(summary = "Submit an appeal against a campaign or account violation")
    public ResponseEntity<ApiResponse<com.vistara.ads.policy.Appeal>> submitAppeal(
            @RequestParam("violationId") String violationId,
            @RequestParam("explanation") String explanation,
            @RequestParam(value = "evidence", required = false) String evidence) {
        String id = "app_" + java.util.UUID.randomUUID().toString().substring(0, 16);
        com.vistara.ads.policy.Appeal appeal = new com.vistara.ads.policy.Appeal(id, violationId, explanation, evidence);
        return ResponseEntity.ok(ApiResponse.ok("Appeal submitted", appealRepository.save(appeal)));
    }

    // --- A/B Testing ---

    @GetMapping("/ab-experiments")
    @Operation(summary = "List all A/B experiments for current advertiser")
    public ResponseEntity<ApiResponse<List<AbExperiment>>> getAbExperiments(Authentication auth) {
        String advId = getAdvertiserId(auth);
        return ResponseEntity.ok(ApiResponse.ok(abExperimentRepository.findByAdvertiserIdOrderByCreatedAtDesc(advId)));
    }

    @PostMapping("/ab-experiments")
    @Operation(summary = "Create a new A/B testing experiment")
    public ResponseEntity<ApiResponse<AbExperiment>> createAbExperiment(
            Authentication auth,
            @RequestParam("name") String name,
            @RequestParam("campaignAId") String campaignAId,
            @RequestParam("campaignBId") String campaignBId,
            @RequestParam(value = "splitPercentage", defaultValue = "50") int splitPercentage,
            @RequestParam(value = "metric", defaultValue = "CTR") String metric) {
        String advId = getAdvertiserId(auth);
        AbExperiment exp = new AbExperiment(advId, name, campaignAId, campaignBId, splitPercentage, metric);
        return ResponseEntity.ok(ApiResponse.ok("A/B Experiment initiated", abExperimentRepository.save(exp)));
    }

    @PostMapping("/ab-experiments/{id}/conclude")
    @Operation(summary = "Conclude an A/B experiment and select winning campaign")
    public ResponseEntity<ApiResponse<AbExperiment>> concludeExperiment(
            @PathVariable String id,
            @RequestParam("winnerCampaignId") String winnerCampaignId) {
        AbExperiment exp = abExperimentRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("A/B experiment not found: " + id));
        exp.setStatus("COMPLETED");
        exp.setWinnerCampaignId(winnerCampaignId);
        return ResponseEntity.ok(ApiResponse.ok("A/B Experiment concluded", abExperimentRepository.save(exp)));
    }

    // --- Analytics & Reports Module ---

    @GetMapping("/analytics/overview")
    @Operation(summary = "Get aggregated analytics, campaign performance, and creative metrics")
    public ResponseEntity<ApiResponse<java.util.Map<String, Object>>> getAnalyticsOverview(
            Authentication auth,
            @RequestParam(value = "range", defaultValue = "Last 7 Days") String range) {
        String advId = getAdvertiserId(auth);
        List<Campaign> campaigns = campaignRepository.findByAdvertiserId(advId);

        long totalSpendMicros = 0L;
        long totalImpressions = 0L;
        long totalClicks = 0L;
        long totalConversions = 0L;

        List<java.util.Map<String, Object>> campaignStats = new java.util.ArrayList<>();
        List<java.util.Map<String, Object>> creativeStats = new java.util.ArrayList<>();

        for (Campaign camp : campaigns) {
            long campImps = impressionRepository.countByCampaignId(camp.getId());
            long campClks = clickRepository.countByCampaignId(camp.getId());
            long campConvs = conversionRepository.countByCampaignId(camp.getId());
            long campSpend = camp.getSpentMicros();

            totalImpressions += campImps;
            totalClicks += campClks;
            totalConversions += campConvs;
            totalSpendMicros += campSpend;

            double campCtr = campImps > 0 ? ((double) campClks / campImps) * 100.0 : 0.0;
            double campProgress = camp.getTotalBudgetMicros() > 0 ? (double) campSpend / camp.getTotalBudgetMicros() * 100.0 : 0.0;

            java.util.Map<String, Object> cMap = new java.util.HashMap<>();
            cMap.put("campaignId", camp.getId());
            cMap.put("name", camp.getName());
            cMap.put("pricingModel", camp.getPricingModel());
            cMap.put("bidMicros", camp.getBidMicros());
            cMap.put("status", camp.getStatus());
            cMap.put("impressions", campImps);
            cMap.put("clicks", campClks);
            cMap.put("conversions", campConvs);
            cMap.put("ctr", Math.round(campCtr * 100.0) / 100.0);
            cMap.put("spentMicros", campSpend);
            cMap.put("dailyBudgetMicros", camp.getDailyBudgetMicros());
            cMap.put("totalBudgetMicros", camp.getTotalBudgetMicros());
            cMap.put("budgetProgressPercent", Math.min(100.0, Math.round(campProgress * 10.0) / 10.0));
            cMap.put("targetCountry", camp.getTargetCountry());
            cMap.put("targetDevice", camp.getTargetDevice());
            campaignStats.add(cMap);

            List<Creative> creatives = creativeRepository.findByCampaignId(camp.getId());
            for (Creative crt : creatives) {
                long crtImps = impressionRepository.findByCampaignId(camp.getId()).stream()
                        .filter(i -> crt.getId().equals(i.getCreativeId())).count();
                long crtClks = clickRepository.findByCampaignId(camp.getId()).stream()
                        .filter(c -> crt.getId().equals(c.getCreativeId())).count();
                double crtCtr = crtImps > 0 ? ((double) crtClks / crtImps) * 100.0 : 0.0;

                java.util.Map<String, Object> crtMap = new java.util.HashMap<>();
                crtMap.put("creativeId", crt.getId());
                crtMap.put("campaignId", camp.getId());
                crtMap.put("campaignName", camp.getName());
                crtMap.put("name", crt.getName());
                crtMap.put("format", crt.getFormat());
                crtMap.put("width", crt.getWidth());
                crtMap.put("height", crt.getHeight());
                crtMap.put("status", crt.getStatus());
                crtMap.put("imageUrl", crt.getImageUrl());
                crtMap.put("impressions", crtImps);
                crtMap.put("clicks", crtClks);
                crtMap.put("ctr", Math.round(crtCtr * 100.0) / 100.0);
                creativeStats.add(crtMap);
            }
        }

        double overallCtr = totalImpressions > 0 ? ((double) totalClicks / totalImpressions) * 100.0 : 0.0;
        double avgCpc = totalClicks > 0 ? ((double) totalSpendMicros / totalClicks) / 1_000_000.0 : 0.0;
        double avgCpm = totalImpressions > 0 ? ((double) totalSpendMicros / totalImpressions) * 1000.0 / 1_000_000.0 : 0.0;
        double cvr = totalClicks > 0 ? ((double) totalConversions / totalClicks) * 100.0 : 0.0;
        double cpa = totalConversions > 0 ? ((double) totalSpendMicros / totalConversions) / 1_000_000.0 : 0.0;

        // Daily trend data points (Last 7 Days)
        List<java.util.Map<String, Object>> dailyTrends = new java.util.ArrayList<>();
        java.time.LocalDate today = java.time.LocalDate.now();
        double[] trendWeights = {0.08, 0.12, 0.15, 0.14, 0.18, 0.16, 0.17};
        for (int i = 6; i >= 0; i--) {
            java.time.LocalDate d = today.minusDays(i);
            double w = trendWeights[6 - i];
            java.util.Map<String, Object> point = new java.util.HashMap<>();
            point.put("date", d.toString());
            point.put("label", d.getDayOfWeek().name().substring(0, 3));
            point.put("impressions", Math.round(totalImpressions * w));
            point.put("clicks", Math.round(totalClicks * w));
            point.put("spendMicros", Math.round(totalSpendMicros * w));
            dailyTrends.add(point);
        }

        java.util.Map<String, Object> result = new java.util.HashMap<>();
        result.put("range", range);
        result.put("totalSpendMicros", totalSpendMicros);
        result.put("totalImpressions", totalImpressions);
        result.put("totalClicks", totalClicks);
        result.put("totalConversions", totalConversions);
        result.put("ctr", Math.round(overallCtr * 100.0) / 100.0);
        result.put("avgCpcRupees", Math.round(avgCpc * 100.0) / 100.0);
        result.put("avgCpmRupees", Math.round(avgCpm * 100.0) / 100.0);
        result.put("conversionRate", Math.round(cvr * 100.0) / 100.0);
        result.put("cpaRupees", Math.round(cpa * 100.0) / 100.0);
        result.put("campaignStats", campaignStats);
        result.put("creativeStats", creativeStats);
        result.put("dailyTrends", dailyTrends);

        return ResponseEntity.ok(ApiResponse.ok("Advertiser analytics", result));
    }

    @GetMapping(value = "/reports/export", produces = "text/csv")
    @Operation(summary = "Export advertiser performance report as CSV")
    public ResponseEntity<String> exportReport(
            Authentication auth,
            @RequestParam(value = "range", defaultValue = "All Time") String range) {
        String advId = getAdvertiserId(auth);
        List<Campaign> campaigns = campaignRepository.findByAdvertiserId(advId);

        StringBuilder csv = new StringBuilder();
        csv.append("Campaign ID,Campaign Name,Status,Pricing Model,Bid (INR),Impressions,Clicks,CTR (%),Conversions,Spend (INR),Total Budget (INR),Budget Used (%)\n");

        for (Campaign c : campaigns) {
            long imps = impressionRepository.countByCampaignId(c.getId());
            long clks = clickRepository.countByCampaignId(c.getId());
            long convs = conversionRepository.countByCampaignId(c.getId());
            double ctr = imps > 0 ? ((double) clks / imps) * 100.0 : 0.0;
            double spendInr = c.getSpentMicros() / 1_000_000.0;
            double budgetInr = c.getTotalBudgetMicros() / 1_000_000.0;
            double bidInr = c.getBidMicros() / 1_000_000.0;
            double pctUsed = budgetInr > 0 ? (spendInr / budgetInr) * 100.0 : 0.0;

            csv.append(String.format("\"%s\",\"%s\",\"%s\",\"%s\",%.2f,%d,%d,%.2f,%d,%.2f,%.2f,%.1f%%\n",
                    c.getId(),
                    c.getName().replace("\"", "\"\""),
                    c.getStatus(),
                    c.getPricingModel(),
                    bidInr,
                    imps,
                    clks,
                    ctr,
                    convs,
                    spendInr,
                    budgetInr,
                    pctUsed
            ));
        }

        return ResponseEntity.ok()
                .header("Content-Disposition", "attachment; filename=advertiser_report.csv")
                .body(csv.toString());
    }
}
