package com.vistara.ads.marketplace;

import com.vistara.ads.advertiser.Advertiser;
import com.vistara.ads.advertiser.AdvertiserRepository;
import com.vistara.ads.common.ApiResponse;
import com.vistara.ads.publisher.Placement;
import com.vistara.ads.publisher.PlacementRepository;
import com.vistara.ads.publisher.Property;
import com.vistara.ads.publisher.PropertyRepository;
import com.vistara.ads.publisher.Publisher;
import com.vistara.ads.publisher.PublisherRepository;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@Tag(name = "Marketplace Transparency & Direct Deals", description = "IAB ads.txt, app-ads.txt, sellers.json, direct marketplace deals and inventory discovery")
public class MarketplaceController {

    private final DirectDealRepository directDealRepository;
    private final PlacementRepository placementRepository;
    private final PropertyRepository propertyRepository;
    private final AdvertiserRepository advertiserRepository;
    private final PublisherRepository publisherRepository;

    public MarketplaceController(
            DirectDealRepository directDealRepository,
            PlacementRepository placementRepository,
            PropertyRepository propertyRepository,
            AdvertiserRepository advertiserRepository,
            PublisherRepository publisherRepository) {
        this.directDealRepository = directDealRepository;
        this.placementRepository = placementRepository;
        this.propertyRepository = propertyRepository;
        this.advertiserRepository = advertiserRepository;
        this.publisherRepository = publisherRepository;
    }

    @GetMapping(value = "/ads.txt", produces = MediaType.TEXT_PLAIN_VALUE)
    @Operation(summary = "IAB Authorized Digital Sellers (ads.txt)")
    public ResponseEntity<String> getAdsTxt() {
        String content = "# Vistara Ads - IAB Authorized Digital Sellers\n" +
                "# Exchange Domain, Publisher Account ID, Relationship Type, Certification Authority ID\n" +
                "vistara.io, pub-102938475610, DIRECT, f08c47fec0942fa0\n" +
                "vistara.io, pub-system-exchange, DIRECT, f08c47fec0942fa0\n";
        return ResponseEntity.ok(content);
    }

    @GetMapping(value = "/app-ads.txt", produces = MediaType.TEXT_PLAIN_VALUE)
    @Operation(summary = "IAB Authorized Mobile App Sellers (app-ads.txt)")
    public ResponseEntity<String> getAppAdsTxt() {
        String content = "# Vistara Ads - IAB Authorized Mobile App Sellers\n" +
                "vistara.io, pub-102938475610, DIRECT, f08c47fec0942fa0\n";
        return ResponseEntity.ok(content);
    }

    @GetMapping(value = "/sellers.json", produces = MediaType.APPLICATION_JSON_VALUE)
    @Operation(summary = "OpenRTB SupplyChain Sellers Registry (sellers.json)")
    public ResponseEntity<Map<String, Object>> getSellersJson() {
        Map<String, Object> seller = Map.of(
                "seller_id", "pub-102938475610",
                "name", "Vistara Ads Verified Media Publisher",
                "seller_type", "PUBLISHER",
                "domain", "techpulse.example.com",
                "is_passthrough", false
        );

        Map<String, Object> registry = Map.of(
                "seller_id", "vistara-network",
                "version", "1.0",
                "contact_email", "compliance@vistara.io",
                "identifiers", List.of(Map.of("name", "TAG-ID", "value", "102938")),
                "sellers", List.of(seller)
        );

        return ResponseEntity.ok(registry);
    }

    @GetMapping("/api/v1/marketplace/inventory")
    @Operation(summary = "Publisher Inventory Marketplace - Browse available inventory placements")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> getAvailableInventory() {
        List<Placement> placements = placementRepository.findAll();
        List<Map<String, Object>> result = new ArrayList<>();

        for (Placement plc : placements) {
            Map<String, Object> item = new HashMap<>();
            item.put("placementId", plc.getId());
            item.put("name", plc.getName());
            item.put("format", plc.getFormat());
            item.put("width", plc.getWidth());
            item.put("height", plc.getHeight());
            item.put("floorCpmMicros", plc.getFloorCpmMicros());
            item.put("propertyId", plc.getPropertyId());

            propertyRepository.findById(plc.getPropertyId()).ifPresent(prop -> {
                item.put("publisherId", prop.getPublisherId());
                item.put("domainOrApp", prop.getDomainOrBundle());
                item.put("propertyType", prop.getType());
                item.put("verificationStatus", prop.getVerificationStatus());
            });

            result.add(item);
        }

        return ResponseEntity.ok(ApiResponse.ok("Available publisher inventory", result));
    }

    @GetMapping("/api/v1/marketplace/direct-deals")
    @Operation(summary = "List direct deals")
    public ResponseEntity<ApiResponse<List<DirectDeal>>> getDirectDeals(
            @RequestParam(value = "advertiserId", required = false) String advertiserId,
            @RequestParam(value = "publisherId", required = false) String publisherId) {
        if (advertiserId != null && !advertiserId.isBlank()) {
            String resolvedAdvId = advertiserRepository.findByUserId(advertiserId)
                    .map(Advertiser::getId)
                    .orElse(advertiserId);
            return ResponseEntity.ok(ApiResponse.ok(directDealRepository.findByAdvertiserId(resolvedAdvId)));
        }
        if (publisherId != null && !publisherId.isBlank()) {
            String resolvedPubId = publisherRepository.findByUserId(publisherId)
                    .map(Publisher::getId)
                    .orElse(publisherId);
            return ResponseEntity.ok(ApiResponse.ok(directDealRepository.findByPublisherId(resolvedPubId)));
        }
        return ResponseEntity.ok(ApiResponse.ok(directDealRepository.findAll()));
    }

    @PostMapping("/api/v1/marketplace/direct-deals")
    @Operation(summary = "Create negotiated direct deal between advertiser and publisher")
    public ResponseEntity<ApiResponse<DirectDeal>> createDirectDeal(
            @RequestParam("advertiserId") String advertiserId,
            @RequestParam("publisherId") String publisherId,
            @RequestParam("placementId") String placementId,
            @RequestParam("dealName") String dealName,
            @RequestParam("fixedCpmMicros") Long fixedCpmMicros) {

        // 1. Resolve advertiserId: can be an Advertiser ID (adv_...) or a User ID (usr_...)
        String resolvedAdvId = advertiserId;
        if (!advertiserRepository.existsById(resolvedAdvId)) {
            Optional<Advertiser> advOpt = advertiserRepository.findByUserId(advertiserId);
            if (advOpt.isPresent()) {
                resolvedAdvId = advOpt.get().getId();
            } else {
                resolvedAdvId = advertiserRepository.findAll().stream().findFirst().map(Advertiser::getId).orElse(advertiserId);
            }
        }

        // 2. Resolve publisherId: can be derived accurately from placementId or property, or from publisherId / userId
        String resolvedPubId = publisherId;
        if (placementId != null && !placementId.isBlank()) {
            Optional<Placement> plcOpt = placementRepository.findById(placementId);
            if (plcOpt.isPresent()) {
                Optional<Property> propOpt = propertyRepository.findById(plcOpt.get().getPropertyId());
                if (propOpt.isPresent()) {
                    resolvedPubId = propOpt.get().getPublisherId();
                }
            }
        }
        if (!publisherRepository.existsById(resolvedPubId)) {
            Optional<Publisher> pubOpt = publisherRepository.findByUserId(resolvedPubId);
            if (pubOpt.isPresent()) {
                resolvedPubId = pubOpt.get().getId();
            } else {
                Optional<Property> propOpt = propertyRepository.findById(publisherId);
                if (propOpt.isPresent()) {
                    resolvedPubId = propOpt.get().getPublisherId();
                } else {
                    resolvedPubId = publisherRepository.findAll().stream().findFirst().map(Publisher::getId).orElse(publisherId);
                }
            }
        }

        String id = "deal_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        DirectDeal deal = new DirectDeal(id, resolvedAdvId, resolvedPubId, placementId, dealName, fixedCpmMicros, "ACTIVE");
        return ResponseEntity.ok(ApiResponse.ok("Direct deal established", directDealRepository.save(deal)));
    }
}
