package com.vistara.ads.common;

import com.vistara.ads.advertiser.*;
import com.vistara.ads.auth.Role;
import com.vistara.ads.auth.User;
import com.vistara.ads.auth.UserRepository;
import com.vistara.ads.publisher.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@Order(1)
public class DemoDataSeeder implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(DemoDataSeeder.class);

    private final UserRepository userRepository;
    private final PublisherRepository publisherRepository;
    private final PropertyRepository propertyRepository;
    private final PlacementRepository placementRepository;
    private final PayoutMethodRepository payoutMethodRepository;
    private final AdvertiserRepository advertiserRepository;
    private final CampaignRepository campaignRepository;
    private final CreativeRepository creativeRepository;
    private final PasswordEncoder passwordEncoder;

    public DemoDataSeeder(
            UserRepository userRepository,
            PublisherRepository publisherRepository,
            PropertyRepository propertyRepository,
            PlacementRepository placementRepository,
            PayoutMethodRepository payoutMethodRepository,
            AdvertiserRepository advertiserRepository,
            CampaignRepository campaignRepository,
            CreativeRepository creativeRepository,
            PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.publisherRepository = publisherRepository;
        this.propertyRepository = propertyRepository;
        this.placementRepository = placementRepository;
        this.payoutMethodRepository = payoutMethodRepository;
        this.advertiserRepository = advertiserRepository;
        this.campaignRepository = campaignRepository;
        this.creativeRepository = creativeRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        seedCompanySuperAdmin();
        seedDemoPublisher();
        seedDemoAdvertiser();
        seedSupportAdmin();
        log.info("Vistara Ads: Demo credentials and baseline records seeded successfully.");
    }

    private void seedCompanySuperAdmin() {
        if (!userRepository.existsByEmail("admin@vistara.io")) {
            User admin = new User(
                    "usr_admin_demo_001",
                    "admin@vistara.io",
                    passwordEncoder.encode("Admin@12345"),
                    "Vistara Super Admin",
                    Role.ROLE_SUPER_ADMIN,
                    "ACTIVE"
            );
            admin.setEmailVerified(true);
            admin.setMobileNumber("+91 98100 12345");
            admin.setMobileVerified(true);
            userRepository.save(admin);
            log.info("Seeded Company Super Admin: admin@vistara.io");
        }
    }

    private void seedSupportAdmin() {
        if (!userRepository.existsByEmail("support@vistara.io")) {
            User support = new User(
                    "usr_support_demo_001",
                    "support@vistara.io",
                    passwordEncoder.encode("Admin@12345"),
                    "Vistara Support Lead",
                    Role.ROLE_SUPER_ADMIN,
                    "ACTIVE"
            );
            support.setEmailVerified(true);
            userRepository.save(support);
            log.info("Seeded Support Lead: support@vistara.io");
        }
    }

    private void seedDemoPublisher() {
        String userId = "usr_pub_demo_001";
        if (!userRepository.existsByEmail("publisher@demo.com")) {
            User user = new User(
                    userId,
                    "publisher@demo.com",
                    passwordEncoder.encode("Demo@12345"),
                    "TechMedia Publisher Networks",
                    Role.ROLE_PUBLISHER,
                    "ACTIVE"
            );
            user.setEmailVerified(true);
            user.setMobileNumber("+91 99200 54321");
            user.setMobileVerified(true);
            userRepository.save(user);
        } else {
            userRepository.findByEmail("publisher@demo.com").ifPresent(u -> {
                u.setStatus("ACTIVE");
                userRepository.save(u);
            });
        }

        // Publisher Entity with Unique API Token
        String pubId = "pub_demo_001";
        String demoApiToken = "vst_pub_demo_9a4f210d7e6c43b8a1f50e82";
        Publisher publisher = publisherRepository.findById(pubId).orElse(null);
        if (publisher == null) {
            publisher = new Publisher(pubId, userId, "TechMedia Global Ltd");
            publisher.setTaxId("GSTIN27AABCU9603R1ZM");
            publisher.setPaymentDetails("Bank: HDFC Bank, A/C: 50100234891234");
            publisher.setApiToken(demoApiToken);
            publisherRepository.save(publisher);
        } else {
            if (publisher.getApiToken() == null || publisher.getApiToken().isBlank()) {
                publisher.setApiToken(demoApiToken);
                publisherRepository.save(publisher);
            }
        }

        // Web Property
        String propId = "prop_demo_001";
        if (!propertyRepository.existsById(propId)) {
            Property property = new Property(propId, pubId, "TechMedia Daily News Portal", "WEBSITE", "techmedia.example.com");
            property.setVerificationStatus("VERIFIED");
            property.setVerificationMethod("DNS_TXT");
            propertyRepository.save(property);
        } else {
            propertyRepository.findById(propId).ifPresent(p -> {
                p.setVerificationStatus("VERIFIED");
                propertyRepository.save(p);
            });
        }

        // Ensure all demo placements exist and are active
        ensurePlacement("plc_demo_728x90", propId, "Homepage Top Leaderboard (728x90)", "BANNER", 728, 90, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_300x250", propId, "Article Sidebar Rectangle (300x250)", "BANNER", 300, 250, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_leaderboard", propId, "Leaderboard Slot Alias (728x90)", "BANNER", 728, 90, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_sidebar", propId, "Sidebar Slot Alias (300x250)", "BANNER", 300, 250, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_300x600", propId, "Sidebar Skyscraper Tower (300x600)", "BANNER", 300, 600, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_320x50", propId, "Mobile Sticky Anchor (320x50)", "BANNER", 320, 50, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_native", propId, "Editorial In-Feed Sponsored Card", "NATIVE", 600, 140, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_video", propId, "In-Article Out-Stream Video (480x270)", "VIDEO", 480, 270, 10000000L); // Floor ₹10
        ensurePlacement("plc_demo_interstitial", propId, "Full-Screen Interstitial Pop-up", "INTERSTITIAL", 640, 480, 10000000L); // Floor ₹10

        // Default Payout Method
        if (!payoutMethodRepository.existsById("pm_demo_001")) {
            PayoutMethod pm = new PayoutMethod("pm_demo_001", pubId, "BANK_TRANSFER", "TechMedia Global Ltd", "50100234891234", "HDFC0001234", null);
            payoutMethodRepository.save(pm);
        }

        log.info("Seeded Demo Publisher: publisher@demo.com (with verified property and 9 ad units across all formats)");
    }

    private void ensurePlacement(String id, String propertyId, String name, String format, int width, int height, long floorCpmMicros) {
        Placement p = placementRepository.findById(id).orElse(null);
        if (p == null) {
            p = new Placement(id, propertyId, name, format, width, height, floorCpmMicros);
            p.setStatus("ACTIVE");
            placementRepository.save(p);
        } else {
            p.setStatus("ACTIVE");
            p.setWidth(width);
            p.setHeight(height);
            p.setFloorCpmMicros(floorCpmMicros);
            placementRepository.save(p);
        }
    }

    private void seedDemoAdvertiser() {
        String userId = "usr_adv_demo_001";
        if (!userRepository.existsByEmail("advertiser@demo.com")) {
            User user = new User(
                    userId,
                    "advertiser@demo.com",
                    passwordEncoder.encode("Demo@12345"),
                    "Apex Brands Growth Team",
                    Role.ROLE_ADVERTISER,
                    "ACTIVE"
            );
            user.setEmailVerified(true);
            user.setMobileNumber("+91 97300 87654");
            user.setMobileVerified(true);
            userRepository.save(user);
        } else {
            userRepository.findByEmail("advertiser@demo.com").ifPresent(u -> {
                u.setStatus("ACTIVE");
                userRepository.save(u);
            });
        }

        // Advertiser Entity with funded balance
        String advId = "adv_demo_001";
        Advertiser advertiser = advertiserRepository.findById(advId).orElse(null);
        if (advertiser == null) {
            advertiser = new Advertiser(advId, userId, "Apex Global Consumer Brands");
            advertiser.setBalanceMicros(50000000000L); // ₹ 50,000 wallet pre-funded
            advertiser.setBillingProfile("Apex Global Inc, 100 Tech Blvd, Bangalore, India");
            advertiserRepository.save(advertiser);
        } else if (advertiser.getBalanceMicros() < 5000000000L) {
            advertiser.setBalanceMicros(50000000000L); // Top-up to ₹50,000 if low
            advertiserRepository.save(advertiser);
        }

        // Demo Campaigns
        String campId1 = "camp_demo_001";
        ensureCampaign(campId1, advId, "Apex Spring Sneakers Launch 2026", "CPM", 20000000L, 20000000000L, 50000000000L);

        String campId2 = "camp_demo_002";
        ensureCampaign(campId2, advId, "Nova Quantum OLED Gaming Laptops", "CPM", 20000000L, 20000000000L, 50000000000L);

        String campId3 = "camp_demo_003";
        ensureCampaign(campId3, advId, "Volt Organic Botanical Energy Elixirs", "CPM", 20000000L, 20000000000L, 50000000000L);

        // --- Campaign 1 Creatives: Apex Sport ---
        ensureCreative(
                "crt_demo_728x90", campId1, "Apex Ultra Sneakers Leaderboard", "BANNER",
                728, 90,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=728&h=90&fit=crop",
                "Apex Performance Sneakers - 50% Off",
                "Engineered for ultimate comfort and athletic speed. Shop now!",
                "https://example.com/apex-sneakers"
        );

        ensureCreative(
                "crt_demo_300x250", campId1, "Apex Ultra Sneakers Box 300x250", "BANNER",
                300, 250,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300&h=250&fit=crop",
                "Apex Ultra Sport",
                "Experience high responsive cushioning. Free shipping today.",
                "https://example.com/apex-sneakers"
        );

        ensureCreative(
                "crt_demo_300x600", campId1, "Apex Velocity Skyscraper Tower", "BANNER",
                300, 600,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300&h=600&fit=crop",
                "Apex High-Top Runners 2026",
                "Next-generation athletic footwear. Breathable knit upper with responsive carbon sole plate.",
                "https://example.com/apex-sneakers"
        );

        ensureCreative(
                "crt_demo_320x50", campId1, "Apex Mobile Sprint Banner", "BANNER",
                320, 50,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=320&h=50&fit=crop",
                "Apex Spring Sale - 50% Off",
                "Free Express Delivery",
                "https://example.com/apex-sneakers"
        );

        ensureCreative(
                "crt_demo_native", campId1, "Sponsored Editorial: Athletic Innovation", "NATIVE",
                600, 140,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=200&h=140&fit=crop",
                "How Pro Marathoners Shave 5 Minutes Off Their Race Times",
                "Biomechanics researchers explain how advanced carbon-fiber midsole technology revolutionizes distance training.",
                "https://example.com/apex-sneakers"
        );

        ensureCreative(
                "crt_demo_video", campId1, "Apex Velocity 2026 Video Ad", "VIDEO",
                480, 270,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=480&h=270&fit=crop",
                "Apex Velocity 2026 - Engineered for Extreme Speed",
                "Watch the new season commercial and unlock exclusive promotional pricing.",
                "https://example.com/apex-sneakers"
        );

        ensureCreative(
                "crt_demo_interstitial", campId1, "Apex VIP Exclusive Pop-Up", "INTERSTITIAL",
                640, 480,
                "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=640&h=300&fit=crop",
                "VIP Member Early Access: Apex 2026 Collection",
                "Get ₹1,500 off your first sneaker order when you join Apex Rewards club today. Limited time offer.",
                "https://example.com/apex-sneakers"
        );

        // --- Campaign 2 Creatives: Nova Quantum Tech (Enables Auto-Rotation) ---
        ensureCreative(
                "crt_demo_728x90_nova", campId2, "Nova Quantum 16 Gaming Laptop", "BANNER",
                728, 90,
                "https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=728&h=90&fit=crop",
                "Nova Quantum OLED 16 - Flat ₹15,000 Off",
                "Ultra-fast 240Hz OLED display & RTX 4090 architecture. Level up your gaming.",
                "https://example.com/nova-laptop"
        );

        ensureCreative(
                "crt_demo_300x250_nova", campId2, "Nova Quantum RTX 4090 Box", "BANNER",
                300, 250,
                "https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=300&h=250&fit=crop",
                "Nova Quantum RTX 4090",
                "Next-gen creator powerhouse with liquid cooling. Order with 2-year warranty.",
                "https://example.com/nova-laptop"
        );

        ensureCreative(
                "crt_demo_300x600_nova", campId2, "Nova Quantum Workstation Tower", "BANNER",
                300, 600,
                "https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=300&h=600&fit=crop",
                "Nova Quantum Workstation Pro",
                "Engineered for 3D modeling, deep learning models, and uncompromising speed.",
                "https://example.com/nova-laptop"
        );

        // --- Campaign 3 Creatives: Volt Organic Energy (Enables Auto-Rotation) ---
        ensureCreative(
                "crt_demo_728x90_volt", campId3, "Volt Organic Botanical Energy Banner", "BANNER",
                728, 90,
                "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=728&h=90&fit=crop",
                "Volt Organic Energy - Pure Botanical Clarity",
                "Clean caffeine from green tea & organic lion's mane. Zero jitters, zero sugar.",
                "https://example.com/volt-energy"
        );

        ensureCreative(
                "crt_demo_300x250_volt", campId3, "Volt Botanical Energy Elixir Box", "BANNER",
                300, 250,
                "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=300&h=250&fit=crop",
                "Volt Organic Energy Elixir",
                "Sustained 8-hour mental focus and stamina. Free sample pack with code VISTARA.",
                "https://example.com/volt-energy"
        );

        ensureCreative(
                "crt_demo_300x600_volt", campId3, "Volt Organic Wellness Skyscraper", "BANNER",
                300, 600,
                "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=300&h=600&fit=crop",
                "Volt High-Performance Wellness",
                "Clinically backed botanical nootropics designed for peak mental clarity.",
                "https://example.com/volt-energy"
        );

        log.info("Seeded Demo Advertiser: advertiser@demo.com (with ₹50,000 balance, 3 campaigns & 13 approved rotating creatives)");
    }

    private void ensureCampaign(String id, String advId, String name, String pricingModel,
                                long bidMicros, long dailyBudgetMicros, long totalBudgetMicros) {
        Campaign campaign = campaignRepository.findById(id).orElse(null);
        if (campaign == null) {
            campaign = new Campaign(id, advId, name, pricingModel, bidMicros, dailyBudgetMicros, totalBudgetMicros, "ALL", "ALL");
            campaign.setStatus("ACTIVE");
            campaignRepository.save(campaign);
        } else {
            campaign.setStatus("ACTIVE");
            campaign.setBidMicros(bidMicros);
            campaignRepository.save(campaign);
        }
    }

    private void ensureCreative(String id, String campaignId, String name, String format,
                                int width, int height, String imageUrl, String title, String description, String landingUrl) {
        Creative c = creativeRepository.findById(id).orElse(null);
        if (c == null) {
            c = new Creative(id, campaignId, name, format, width, height, imageUrl, title, description, landingUrl);
            c.setStatus("APPROVED");
            creativeRepository.save(c);
        } else {
            c.setStatus("APPROVED");
            c.setWidth(width);
            c.setHeight(height);
            c.setImageUrl(imageUrl);
            c.setTitle(title);
            c.setDescription(description);
            c.setLandingUrl(landingUrl);
            creativeRepository.save(c);
        }
    }
}
