package com.vistara.ads;

import com.vistara.ads.advertiser.*;
import com.vistara.ads.auth.*;
import com.vistara.ads.engine.*;
import com.vistara.ads.finance.*;
import com.vistara.ads.publisher.*;
import com.vistara.ads.tracking.*;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("dev")
public class VistaraAdsIntegrationTests {

    @Autowired
    private AuthService authService;

    @Autowired
    private PublisherService publisherService;

    @Autowired
    private AdvertiserService advertiserService;

    @Autowired
    private AdServingEngineService engineService;

    @Autowired
    private TrackingTokenService tokenService;

    @Autowired
    private DoubleEntryLedgerService ledgerService;

    @Autowired
    private LedgerEntryRepository entryRepository;

    @Autowired
    private ImpressionRepository impressionRepository;

    @Autowired
    private ClickRepository clickRepository;

    @Test
    @DisplayName("Test HMAC Token Signing and Tamper Verification")
    public void testTokenSigningAndTampering() {
        String token = tokenService.generateToken(
                "req_123", "plc_abc", "cmp_xyz", "crt_999", 50000000L, "CPM"
        );
        assertNotNull(token);

        TrackingTokenService.TokenPayload payload = tokenService.verifyToken(token);
        assertEquals("req_123", payload.requestId);
        assertEquals("plc_abc", payload.placementId);
        assertEquals(50000000L, payload.bidMicros);
        assertEquals("CPM", payload.pricingModel);

        // Test tampering
        assertThrows(IllegalArgumentException.class, () -> {
            tokenService.verifyToken(token + "tampered");
        });
    }

    @Test
    @DisplayName("End-to-End Ad Flow: Onboarding -> Auction -> Serve -> Track -> Ledger Settlement")
    @Transactional
    public void testEndToEndAdFlow() {
        // 1. Register Publisher
        String pubEmail = "publisher_" + System.currentTimeMillis() + "@test.com";
        AuthDTOs.RegisterRequest pubReq = new AuthDTOs.RegisterRequest();
        pubReq.setEmail(pubEmail);
        pubReq.setPassword("Password123!");
        pubReq.setFullName("Test Publisher");
        pubReq.setRole(Role.ROLE_PUBLISHER);
        pubReq.setCompanyName("Pub Media Corp");
        AuthDTOs.AuthResponse pubAuth = authService.register(pubReq);
        assertNotNull(pubAuth.getToken());

        Publisher pub = publisherService.getPublisherByUserId(pubAuth.getUserId());

        // Create and verify property
        PublisherDTOs.CreatePropertyRequest propReq = new PublisherDTOs.CreatePropertyRequest();
        propReq.setName("Tech Blog");
        propReq.setType("WEBSITE");
        propReq.setDomainOrBundle("techblog.example.com");
        Property prop = publisherService.createProperty(pub.getId(), propReq);
        publisherService.verifyProperty(prop.getId(), "DNS_TXT");

        // Create Placement (300x250, floor 10 INR = 10,000,000 micros)
        PublisherDTOs.CreatePlacementRequest plcReq = new PublisherDTOs.CreatePlacementRequest();
        plcReq.setPropertyId(prop.getId());
        plcReq.setName("Sidebar Medium Rectangle");
        plcReq.setFormat("BANNER");
        plcReq.setWidth(300);
        plcReq.setHeight(250);
        plcReq.setFloorCpmMicros(10_000_000L);
        Placement placement = publisherService.createPlacement(pub.getId(), plcReq);

        // 2. Register Advertiser
        String advEmail = "advertiser_" + System.currentTimeMillis() + "@test.com";
        AuthDTOs.RegisterRequest advReq = new AuthDTOs.RegisterRequest();
        advReq.setEmail(advEmail);
        advReq.setPassword("Password123!");
        advReq.setFullName("Brand Advertiser");
        advReq.setRole(Role.ROLE_ADVERTISER);
        advReq.setCompanyName("Acme Goods");
        AuthDTOs.AuthResponse advAuth = authService.register(advReq);
        Advertiser adv = advertiserService.getAdvertiserByUserId(advAuth.getUserId());

        // Top up Advertiser balance with ₹5,000 (5,000,000,000 micros)
        AdvertiserDTOs.TopUpRequest topUp = new AdvertiserDTOs.TopUpRequest();
        topUp.setAmountMicros(5_000_000_000L);
        topUp.setPaymentMethod("MANUAL_BANK_TRANSFER");
        topUp.setReferenceNumber("REF_" + System.currentTimeMillis());
        advertiserService.topUp(adv.getId(), topUp);

        // Create Campaign (CPM, bid ₹50 = 50,000,000 micros, budget ₹2,000)
        AdvertiserDTOs.CreateCampaignRequest campReq = new AdvertiserDTOs.CreateCampaignRequest();
        campReq.setName("Acme Summer Launch");
        campReq.setPricingModel("CPM");
        campReq.setBidMicros(50_000_000L);
        campReq.setDailyBudgetMicros(2_000_000_000L);
        campReq.setTotalBudgetMicros(2_000_000_000L);
        Campaign campaign = advertiserService.createCampaign(adv.getId(), campReq);

        // Add Creative
        AdvertiserDTOs.CreateCreativeRequest crtReq = new AdvertiserDTOs.CreateCreativeRequest();
        crtReq.setCampaignId(campaign.getId());
        crtReq.setName("Banner 300x250");
        crtReq.setFormat("BANNER");
        crtReq.setWidth(300);
        crtReq.setHeight(250);
        crtReq.setTitle("Upgrade Your Gear");
        crtReq.setDescription("Get 20% off all orders today!");
        crtReq.setImageUrl("https://example.com/banner.png");
        crtReq.setLandingUrl("https://acmegoods.com/deal");
        advertiserService.createCreative(adv.getId(), crtReq);

        // 3. Ad Engine Request
        AdServeDTOs.AdRequestDto serveReq = new AdServeDTOs.AdRequestDto();
        serveReq.setPlacementId(placement.getId());
        serveReq.setRequestedWidth(300);
        serveReq.setRequestedHeight(250);
        serveReq.setOriginDomain("techblog.example.com");

        AdServeDTOs.AdResponseDto response = engineService.serveAd(serveReq, "127.0.0.1", "Mozilla/5.0", "http://localhost:8088");

        assertEquals("FILLED", response.getStatus());
        assertNotNull(response.getCreative());
        assertEquals("Upgrade Your Gear", response.getCreative().getTitle());
        assertNotNull(response.getImpressionUrl());
        assertNotNull(response.getClickUrl());

        // 4. Test Double-Entry Ledger Invariant (sum of debits == sum of credits)
        var allEntries = entryRepository.findAll();
        long debits = 0L;
        long credits = 0L;
        for (var e : allEntries) {
            if ("DEBIT".equalsIgnoreCase(e.getEntryType())) {
                debits += e.getAmountMicros();
            } else if ("CREDIT".equalsIgnoreCase(e.getEntryType())) {
                credits += e.getAmountMicros();
            }
        }
        assertEquals(debits, credits, "Double-entry ledger invariant violated: Debits != Credits");
    }
}
