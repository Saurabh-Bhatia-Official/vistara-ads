package com.vistara.ads.publisher;

import com.vistara.ads.common.ApiResponse;
import com.vistara.ads.common.RequestUrlUtils;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/publisher")
@Tag(name = "Publisher", description = "Publisher properties, placements, and code generation")
public class PublisherController {

    private final PublisherService publisherService;
    private final PublisherBlocklistRepository blocklistRepository;
    private final PayoutMethodRepository payoutMethodRepository;
    private final com.vistara.ads.policy.ViolationRepository violationRepository;
    private final com.vistara.ads.policy.AppealRepository appealRepository;
    private final RequestUrlUtils requestUrlUtils;

    public PublisherController(
            PublisherService publisherService,
            PublisherBlocklistRepository blocklistRepository,
            PayoutMethodRepository payoutMethodRepository,
            com.vistara.ads.policy.ViolationRepository violationRepository,
            com.vistara.ads.policy.AppealRepository appealRepository,
            RequestUrlUtils requestUrlUtils) {
        this.publisherService = publisherService;
        this.blocklistRepository = blocklistRepository;
        this.payoutMethodRepository = payoutMethodRepository;
        this.violationRepository = violationRepository;
        this.appealRepository = appealRepository;
        this.requestUrlUtils = requestUrlUtils;
    }

    private String getPublisherId(Authentication authentication) {
        String userId = (String) authentication.getPrincipal();
        return publisherService.getPublisherByUserId(userId).getId();
    }

    @PostMapping("/properties")
    @Operation(summary = "Add a new website or app property")
    public ResponseEntity<ApiResponse<Property>> createProperty(
            Authentication auth, @Valid @RequestBody PublisherDTOs.CreatePropertyRequest req) {
        String publisherId = getPublisherId(auth);
        Property property = publisherService.createProperty(publisherId, req);
        return ResponseEntity.ok(ApiResponse.ok("Property created", property));
    }

    @GetMapping("/properties")
    @Operation(summary = "List all properties for the publisher")
    public ResponseEntity<ApiResponse<List<Property>>> getProperties(Authentication auth) {
        String publisherId = getPublisherId(auth);
        List<Property> properties = publisherService.getProperties(publisherId);
        return ResponseEntity.ok(ApiResponse.ok(properties));
    }

    @PostMapping("/properties/{id}/verify")
    @Operation(summary = "Verify property ownership (DNS TXT, meta tag, or hosted file)")
    public ResponseEntity<ApiResponse<Property>> verifyProperty(
            @PathVariable("id") String propertyId,
            @RequestParam(value = "method", defaultValue = "DNS_TXT") String method) {
        Property property = publisherService.verifyProperty(propertyId, method);
        return ResponseEntity.ok(ApiResponse.ok("Property verified successfully", property));
    }

    @PostMapping("/placements")
    @Operation(summary = "Create an ad placement slot")
    public ResponseEntity<ApiResponse<Placement>> createPlacement(
            Authentication auth, @Valid @RequestBody PublisherDTOs.CreatePlacementRequest req) {
        String publisherId = getPublisherId(auth);
        Placement placement = publisherService.createPlacement(publisherId, req);
        return ResponseEntity.ok(ApiResponse.ok("Placement created", placement));
    }

    @GetMapping("/properties/{id}/placements")
    @Operation(summary = "List all placements for a property")
    public ResponseEntity<ApiResponse<List<Placement>>> getPlacements(@PathVariable("id") String propertyId) {
        List<Placement> placements = publisherService.getPlacements(propertyId);
        return ResponseEntity.ok(ApiResponse.ok(placements));
    }

    @GetMapping("/placements")
    @Operation(summary = "List all placements across all properties for current publisher")
    public ResponseEntity<ApiResponse<List<Placement>>> getAllPlacements(Authentication auth) {
        String publisherId = getPublisherId(auth);
        List<Placement> placements = publisherService.getAllPlacementsForPublisher(publisherId);
        return ResponseEntity.ok(ApiResponse.ok(placements));
    }

    @GetMapping("/placements/{id}/code")
    @Operation(summary = "Get HTML tag code and Flutter snippet for a placement")
    public ResponseEntity<ApiResponse<PublisherDTOs.PlacementCodeResponse>> getPlacementCode(
            @PathVariable("id") String placementId, HttpServletRequest request) {
        String host = requestUrlUtils.resolveBaseUrl(request);
        PublisherDTOs.PlacementCodeResponse code = publisherService.getPlacementCode(placementId, host);
        return ResponseEntity.ok(ApiResponse.ok(code));
    }

    // --- Unique Publisher API Token ---

    @GetMapping("/api-token")
    @Operation(summary = "Retrieve current unique API token for publisher")
    public ResponseEntity<ApiResponse<PublisherDTOs.ApiTokenResponse>> getApiToken(Authentication auth) {
        String publisherId = getPublisherId(auth);
        PublisherDTOs.ApiTokenResponse tokenRes = publisherService.getOrCreateApiToken(publisherId);
        return ResponseEntity.ok(ApiResponse.ok("Publisher API token retrieved", tokenRes));
    }

    @PostMapping("/api-token/regenerate")
    @Operation(summary = "Regenerate unique API token for publisher (revoking old token)")
    public ResponseEntity<ApiResponse<PublisherDTOs.ApiTokenResponse>> regenerateApiToken(Authentication auth) {
        String publisherId = getPublisherId(auth);
        PublisherDTOs.ApiTokenResponse tokenRes = publisherService.regenerateApiToken(publisherId);
        return ResponseEntity.ok(ApiResponse.ok("Publisher API token regenerated successfully", tokenRes));
    }

    // --- Blocklists ---

    @GetMapping("/blocklists")
    @Operation(summary = "List publisher category and domain blocklists")
    public ResponseEntity<ApiResponse<List<PublisherBlocklist>>> getBlocklists(Authentication auth) {
        String publisherId = getPublisherId(auth);
        return ResponseEntity.ok(ApiResponse.ok(blocklistRepository.findByPublisherId(publisherId)));
    }

    @PostMapping("/blocklists")
    @Operation(summary = "Add a category or domain to blocklist")
    public ResponseEntity<ApiResponse<PublisherBlocklist>> addBlocklist(
            Authentication auth,
            @RequestParam(value = "category", required = false) String category,
            @RequestParam(value = "domain", required = false) String domain) {
        String publisherId = getPublisherId(auth);
        String id = "blk_" + java.util.UUID.randomUUID().toString().substring(0, 16);
        PublisherBlocklist blk = new PublisherBlocklist(id, publisherId, category, domain);
        return ResponseEntity.ok(ApiResponse.ok("Blocked successfully", blocklistRepository.save(blk)));
    }

    @DeleteMapping("/blocklists/{id}")
    @Operation(summary = "Remove an entry from blocklist")
    public ResponseEntity<ApiResponse<Void>> removeBlocklist(@PathVariable("id") String id) {
        blocklistRepository.deleteById(id);
        return ResponseEntity.ok(ApiResponse.ok("Entry removed", null));
    }

    // --- Payout Methods ---

    @GetMapping("/payout-methods")
    @Operation(summary = "List publisher payout accounts (Bank / UPI)")
    public ResponseEntity<ApiResponse<List<PayoutMethod>>> getPayoutMethods(Authentication auth) {
        String publisherId = getPublisherId(auth);
        return ResponseEntity.ok(ApiResponse.ok(payoutMethodRepository.findByPublisherId(publisherId)));
    }

    @PostMapping("/payout-methods")
    @Operation(summary = "Add a bank account or UPI ID for payouts")
    public ResponseEntity<ApiResponse<PayoutMethod>> addPayoutMethod(
            Authentication auth,
            @RequestParam(value = "type", defaultValue = "BANK_TRANSFER") String type,
            @RequestParam(value = "holder", required = false) String holder,
            @RequestParam(value = "accountNumber", required = false) String accountNumber,
            @RequestParam(value = "ifsc", required = false) String ifsc,
            @RequestParam(value = "upiId", required = false) String upiId) {
        String publisherId = getPublisherId(auth);
        String id = "pm_" + java.util.UUID.randomUUID().toString().substring(0, 16);
        PayoutMethod pm = new PayoutMethod(id, publisherId, type, holder, accountNumber, ifsc, upiId);
        return ResponseEntity.ok(ApiResponse.ok("Payout method saved", payoutMethodRepository.save(pm)));
    }

    // --- Policy Center & Appeals ---

    @GetMapping("/violations")
    @Operation(summary = "List policy violations for publisher")
    public ResponseEntity<ApiResponse<List<com.vistara.ads.policy.Violation>>> getViolations(Authentication auth) {
        String userId = (String) auth.getPrincipal();
        return ResponseEntity.ok(ApiResponse.ok(violationRepository.findByUserId(userId)));
    }

    @PostMapping("/appeals")
    @Operation(summary = "Submit an appeal against a violation")
    public ResponseEntity<ApiResponse<com.vistara.ads.policy.Appeal>> submitAppeal(
            @RequestParam("violationId") String violationId,
            @RequestParam("explanation") String explanation,
            @RequestParam(value = "evidence", required = false) String evidence) {
        String id = "app_" + java.util.UUID.randomUUID().toString().substring(0, 16);
        com.vistara.ads.policy.Appeal appeal = new com.vistara.ads.policy.Appeal(id, violationId, explanation, evidence);
        return ResponseEntity.ok(ApiResponse.ok("Appeal submitted", appealRepository.save(appeal)));
    }
}
