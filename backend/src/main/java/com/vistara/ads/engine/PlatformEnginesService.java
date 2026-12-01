package com.vistara.ads.engine;

import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class PlatformEnginesService {

    public record EngineInfo(
            String id,
            String name,
            String role,
            String tagline,
            String status,
            double latencyMs,
            long throughputRps,
            double uptimePercentage,
            Map<String, Object> telemetry
    ) {}

    public List<EngineInfo> getAllEngines() {
        List<EngineInfo> engines = new ArrayList<>();

        engines.add(new EngineInfo(
                "ad-server",
                "Ad Server",
                "Delivery",
                "Deliver ads to publisher inventory",
                "OPERATIONAL",
                1.4,
                240500,
                99.998,
                Map.of("activePlacements", 1250, "edgeNodes", 48, "cacheHitRatio", "94.2%")
        ));

        engines.add(new EngineInfo(
                "ad-exchange",
                "Ad Exchange",
                "Exchange",
                "Match campaigns with inventory",
                "OPERATIONAL",
                2.1,
                195000,
                99.995,
                Map.of("rtbProtocols", List.of("OpenRTB 2.5", "OpenRTB 3.0"), "activeBidders", 14)
        ));

        engines.add(new EngineInfo(
                "ad-matching",
                "Ad Matching",
                "Optimization",
                "Select relevant ads",
                "OPERATIONAL",
                1.8,
                180000,
                99.999,
                Map.of("algorithm", "Multi-Armed Bandit + Floor Optimization", "formatSupport", "Display, Native, Video")
        ));

        engines.add(new EngineInfo(
                "targeting-engine",
                "Targeting Engine",
                "Audience",
                "Geo, device, audience targeting",
                "OPERATIONAL",
                0.9,
                290000,
                99.999,
                Map.of("geoResolution", "City/Country ISO", "deviceFingerprinting", "User-Agent Client Hints")
        ));

        engines.add(new EngineInfo(
                "bidding-engine",
                "Bidding Engine",
                "Auction",
                "Handle CPM, CPC, CPA",
                "OPERATIONAL",
                1.5,
                210000,
                99.997,
                Map.of("supportedModels", List.of("CPM", "CPC", "CPA"), "auctionType", "Second Price Sealed Bid")
        ));

        engines.add(new EngineInfo(
                "tracking-engine",
                "Tracking Engine",
                "Telemetry",
                "Track impressions & conversions",
                "OPERATIONAL",
                1.1,
                350000,
                99.999,
                Map.of("impressionVerification", "IAB 50% / 1-sec Viewability", "attributionWindow", "30 Days")
        ));

        engines.add(new EngineInfo(
                "fraud-detection",
                "Fraud Detection",
                "Security",
                "Identify invalid traffic",
                "OPERATIONAL",
                2.4,
                165000,
                99.994,
                Map.of("rulesActive", 28, "botFilter", "Active", "velocityCheckThreshold", "5 clicks/min")
        ));

        engines.add(new EngineInfo(
                "revenue-engine",
                "Revenue Engine",
                "Monetization",
                "Calculate earnings",
                "OPERATIONAL",
                3.2,
                95000,
                99.999,
                Map.of("defaultSplit", "70/30", "precision", "Micro-currency (10^-6)", "auditStrictness", "Double-Entry")
        ));

        engines.add(new EngineInfo(
                "payment-engine",
                "Payment Engine",
                "Settlement",
                "Handle payments & payouts",
                "OPERATIONAL",
                4.1,
                45000,
                99.998,
                Map.of("gateways", List.of("Stripe", "Razorpay", "Bank Wire"), "autoDisbursementThreshold", "INR 100")
        ));

        engines.add(new EngineInfo(
                "reporting-engine",
                "Reporting Engine",
                "Analytics",
                "Generate reports",
                "OPERATIONAL",
                5.6,
                60000,
                99.995,
                Map.of("rollupFrequency", "Hourly & Daily", "dimensions", List.of("date", "device", "country", "placement", "campaign"))
        ));

        engines.add(new EngineInfo(
                "notification-engine",
                "Notification Engine",
                "Messaging",
                "Alerts & updates",
                "OPERATIONAL",
                1.7,
                110000,
                99.998,
                Map.of("channels", List.of("In-App", "Email", "Webhook"), "deliverySLA", "< 500ms")
        ));

        engines.add(new EngineInfo(
                "api-sdk-engine",
                "API & SDK Engine",
                "Developer",
                "Connect apps & systems",
                "OPERATIONAL",
                1.2,
                310000,
                99.999,
                Map.of("webTagVersion", "vistara.js v2.4", "flutterSdkVersion", "v1.2.0", "openApiVersion", "3.0")
        ));

        return engines;
    }

    public EngineInfo getEngineDiagnostics(String engineId) {
        return getAllEngines().stream()
                .filter(e -> e.id().equalsIgnoreCase(engineId))
                .findFirst()
                .orElse(null);
    }
}
