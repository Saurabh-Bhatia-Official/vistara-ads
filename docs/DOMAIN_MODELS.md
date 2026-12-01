# Vistara Ads – Distributed Domain Models Architecture

This document describes the distributed object-oriented domain models powering the Vistara Ad Monetization Platform across both frontend (Flutter) and backend (Spring Boot + Neon PostgreSQL + ImageKit.io).

For database, ImageKit.io asset storage, and Vercel deployment details, see [INFRASTRUCTURE_AND_DEPLOYMENT.md](INFRASTRUCTURE_AND_DEPLOYMENT.md).

---

## 1. Core Architecture Overview

Vistara Ads operates as an independent ad monetization network connecting two primary stakeholders:
1. **Publishers**: Digital space owners (websites and mobile applications) who monetize their traffic.
2. **Advertisers**: Brands and businesses who create campaigns and bid on publisher ad units.

The **Ad Serving Engine** matches eligible advertiser campaigns with publisher placement slots through real-time first-price CPM/CPC auctions.

```
+-----------------------------------------------------------------------------------+
|                              VISTARA ADS NETWORK                                  |
+-----------------------------------------------------------------------------------+
       |                                                               |
       v                                                               v
+--------------------------+                       +--------------------------------+
|     PUBLISHER DOMAIN     |                       |       ADVERTISER DOMAIN        |
+--------------------------+                       +--------------------------------+
| - Publisher (Account)    |                       | - Advertiser (Account & Wallet)|
| - Property (Website/App) |                       | - Campaign (Budget & Targeting)|
| - Placement (Ad Units)   |                       | - Creative (Banners & Assets)  |
| - PublisherEarnings      |                       | - ConversionAction (Postbacks) |
| - PayoutMethod & Payouts |                       | - AbExperiment (A/B Testing)   |
+--------------------------+                       +--------------------------------+
       \                                                               /
        \                                                             /
         +-----------------------------------------------------------+
         |                 PLATFORM AD SERVING ENGINE                |
         |  - Real-time First-Price CPM Auction                      |
         |  - Geo & Device Audience Targeting                        |
         |  - Floor Price Validation (Placement.floorCpmMicros)      |
         |  - Impression & Click Fraud Detection                     |
         +-----------------------------------------------------------+
```

---

## 2. Publisher Domain Models (`frontend/lib/models/publisher/`)

### A. `PublisherModel` (`publisher_model.dart`)
- **Purpose**: Represents the publisher organization or individual entity.
- **Fields**:
  - `id`: Unique publisher identifier (e.g., `pub_demo_001`).
  - `userId`: Associated platform user credentials.
  - `companyName`: Name of the publishing house or digital media firm.
  - `taxId`: GST / PAN / Tax identification number.
  - `paymentDetails`: Primary payout preferences.

### B. `PropertyModel` (`property_model.dart`)
- **Purpose**: Represents an authorized digital medium (Website, Subdomain, or Mobile App).
- **Fields**:
  - `id`: Unique property identifier (e.g., `prop_demo_001`).
  - `publisherId`: Owning publisher.
  - `name`: Display name (e.g., `TechMedia Daily News Portal`).
  - `type`: `WEBSITE` or `MOBILE_APP`.
  - `domainOrBundle`: Fully qualified domain (e.g., `techmedia.example.com`) or package ID (`com.techmedia.app`).
  - `verificationToken`: Secure token generated for ownership validation.
  - `verificationStatus`: `PENDING`, `VERIFIED`, or `REJECTED`.
  - `verificationMethod`: `DNS_TXT`, `META_TAG`, `HOSTED_FILE`, or `SDK_KEY`.
- **Key Methods & Getters**:
  - `adsTxtEntry(pubId)`: Returns standard IAB authorized sellers line: `vistara.io, {pubId}, DIRECT, f08c47fec0942fa0`.
  - `dnsTxtRecord`: `vistara-site-verification={token}`.
  - `htmlMetaTag`: `<meta name="vistara-site-verification" content="{token}">`.

### C. `PlacementModel` (`placement_model.dart`)
- **Purpose**: Represents a designated ad unit slot embedded on a verified Property.
- **Standard Dimensions**:
  - `728x90`: Leaderboard Banner (Header & Footer)
  - `300x250`: Medium Rectangle (Content inline & Sidebar)
  - `300x600`: Half-Page Poster (Sticky sidebar)
  - `970x250`: Billboard Masthead (Top of desktop pages)
  - `320x50`: Mobile Sticky Leaderboard (Smartphones)
- **Fields**:
  - `id`: Placement slot identifier (e.g., `plc_demo_728x90`).
  - `propertyId`: Target property.
  - `name`: Display name (e.g., `Homepage Top Leaderboard 728x90`).
  - `format`: `BANNER`, `NATIVE`, `INTERSTITIAL`, or `REWARDED`.
  - `width` & `height`: Exact pixel dimensions.
  - `floorCpmMicros`: Minimum winning bid in micro-units (e.g., `50000000` = ₹50.00 CPM).
  - `status`: `ACTIVE` or `PAUSED`.

### D. `PlacementCodeModel` (`placement_model.dart`)
- **Purpose**: Integration tags generated automatically for zero-friction publisher deployment.
- **Snippets**:
  - `directHtmlSnippet`: Ready-to-paste `<iframe>` tag for WordPress, Wix, Webflow, Shopify, or raw HTML.
  - `jsTagSnippet`: Asynchronous `<script>` tag with programmatic auction loader.
  - `flutterSdkSnippet`: `VistaraBannerAd` widget for Flutter Android, iOS, and Web.
  - `restCurlSnippet`: HTTP REST endpoint for native game engines and server-side ad rendering.

### E. `PublisherEarningsModel` (`earnings_model.dart`)
- **Fields**:
  - `estimatedEarningsMicros`: Real-time unfinalized revenue from live impressions.
  - `finalizedEarningsMicros`: Monthly reconciled balance ready for bank withdrawal.
  - `totalImpressions`: Validated ad views rendered.
  - `totalClicks`: Verified ad clicks.
  - `ctr`: Click-Through Rate percentage (`(clicks / impressions) * 100`).
  - `rpm`: Revenue per thousand impressions (`(earnings / impressions) * 1000`).

### F. `PayoutMethodModel` & `WithdrawalModel` (`payout_model.dart`)
- **Fields**:
  - `PayoutMethodModel`: Bank Account (account number, IFSC code, account holder) or UPI (`upiId`).
  - `WithdrawalModel`: Transfer requests, status (`REQUESTED`, `APPROVED`, `PAID`), and bank transaction reference.

---

## 3. Advertiser Domain Models (`frontend/lib/models/advertiser/`)

### A. `AdvertiserModel` (`advertiser_model.dart`)
- **Purpose**: Represents the advertiser business account.
- **Fields**:
  - `id`: Unique advertiser ID (e.g., `adv_demo_001`).
  - `userId`: Associated user credentials.
  - `companyName`: Brand or company name (e.g., `Apex Electronics India`).
  - `walletBalanceMicros`: Current prepaid balance available for ad spend.
  - `creditLimitMicros`: Post-paid credit limit for approved enterprise advertisers.
  - `status`: `ACTIVE` or `SUSPENDED`.

### B. `CampaignModel` (`campaign_model.dart`)
- **Purpose**: High-level marketing campaign defining budgets, bidding, and audience criteria.
- **Fields**:
  - `id`: Campaign identifier (e.g., `camp_demo_001`).
  - `advertiserId`: Owning advertiser.
  - `name`: Campaign name (e.g., `Summer Brand Awareness`).
  - `status`: `ACTIVE`, `PAUSED`, `PENDING_REVIEW`, `DRAFT`, or `COMPLETED`.
  - `pricingModel`: `CPM` (Cost per 1,000 Impressions) or `CPC` (Cost per Click).
  - `bidMicros`: Maximum bid price (e.g., `25000000` = ₹25.00 CPM).
  - `dailyBudgetMicros`: Daily spending cap to ensure uniform pacing.
  - `totalBudgetMicros`: Lifetime budget ceiling.
  - `spentMicros`: Cumulative spend deducted in real time.
  - `targetCountry`: Geotargeting ISO-2 code (e.g., `IN`, `US`, `GB`, or `ALL`).
  - `targetDevice`: Device platform (`DESKTOP`, `MOBILE`, `TABLET`, or `ALL`).

### C. `CreativeModel` (`creative_model.dart`)
- **Purpose**: Visual and textual advertisement asset attached to a Campaign.
- **Fields**:
  - `id`: Creative asset ID (e.g., `crt_demo_728x90`).
  - `campaignId`: Parent campaign.
  - `name`: Asset name (e.g., `Apex 728x90 Header Display Banner`).
  - `format`: `BANNER`, `NATIVE`, or `INTERSTITIAL`.
  - `width` & `height`: Dimensions matching standard publisher placement slots.
  - `imageUrl`: ImageKit.io CDN URL of the hosted banner image (or external URL; supports PNG, JPG, WebP, GIF, SVG).
  - `title`: Headline copy (e.g., `Upgrade Your Gear – 40% Off`).
  - `description`: Supporting body copy.
  - `landingUrl`: Destination URL when a user clicks the advertisement.
  - `status`: `APPROVED`, `PENDING_REVIEW`, or `REJECTED`.

### D. `ConversionActionModel` (`conversion_model.dart`)
- **Purpose**: Conversion attribution tracking (Purchases, Sign-ups, Leads, Page Views).
- **Fields**:
  - `id`: Conversion action identifier.
  - `advertiserId`: Owning advertiser.
  - `name`: Conversion goal name (e.g., `Completed Checkout`).
  - `category`: `PURCHASE`, `SIGN_UP`, `LEAD`, `PAGE_VIEW`.
  - `postbackUrl`: Server-to-server postback callback.

### E. `AbExperimentModel` (`ab_experiment_model.dart`)
- **Purpose**: Split-testing engine comparing two campaigns side-by-side.
- **Fields**:
  - `name`: Experiment title.
  - `campaignAId` & `campaignBId`: Compared campaigns.
  - `splitPercentage`: Traffic distribution (e.g., 50/50).
  - `metric`: Evaluated KPI (`CTR`, `CONVERSION_RATE`, `CPA`, `ROAS`).
  - `status`: `RUNNING` or `CONCLUDED`.

### F. `InvoiceModel` (`invoice_model.dart`)
- **Purpose**: Tax invoices and receipts for wallet top-ups and monthly advertising spend.
- **Fields**:
  - `amountMicros`: Net advertising cost.
  - `taxMicros`: Applicable GST / VAT charges.
  - `status`: `PAID`, `PENDING`, or `OVERDUE`.
  - `pdfUrl`: Downloadable tax invoice PDF.

---

## 4. Platform Engine Models (`frontend/lib/models/common/`)

### `PlatformEngineModel` (`platform_engine_model.dart`)
Represents the **12 Core Platform Engines** displayed in the platform overview:
1. **Ad Server Engine**: Low-latency ad serving (<15ms)
2. **Ad Exchange Engine**: Automated publisher-advertiser matching
3. **Ad Matching Engine**: Contextual and taxonomy relevance
4. **Targeting Engine**: Geographic, device, and audience segmentation
5. **Bidding Engine**: First-price CPM & CPC auction resolution
6. **Tracking Engine**: Impression beacons and conversion attribution
7. **Fraud Detection Engine**: Bot filtering and invalid traffic suppression
8. **Revenue Engine**: Publisher revenue-share calculation
9. **Payment Engine**: Multi-rail automated payouts
10. **Reporting Engine**: Analytics rollups and aggregation
11. **Notification Engine**: Real-time alerts and webhooks
12. **API & SDK Engine**: REST endpoints and client SDKs
