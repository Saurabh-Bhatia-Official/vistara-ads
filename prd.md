# Vistara Ads – Complete Independent Ad Monetization Platform
## Master Product Requirements Document (PRD)

*Document Version: 2.1.0 (Master Release)*  
*Platform Name: Vistara Ads*  
*Architecture: Independent In-House Ad Serving & Monetization Ecosystem*  
*Technology Stack: Java Spring Boot 3.3.5 · Flutter Multi-Platform (Web, Android, iOS, Desktop) · Neon PostgreSQL (Double-Entry Financial Ledger & Event Store)*  

---

## 1. Executive Summary & Project Vision

Vistara Ads is a complete, independent digital advertising network inspired by the business model, transparency, and capabilities of Google AdSense and modern ad networks, but engineered entirely from scratch under full in-house proprietary control. 

The platform relies on **zero ready-made advertising networks**, **zero third-party ad serving engines** (such as Prebid, Google AdSense, Google Ad Manager, or AppLovin), and **zero white-label management services**. Every component—including the real-time auction engine, Bayesian predictive CTR ranking, double-entry financial ledger, HMAC tracking beacons, fraud prevention filters, publisher integration tags, and mobile SDKs—is built from the ground up.

### 1.1 The Three Primary User Panels

1. **Company Super Admin Panel:** Complete ownership, operational management, financial auditing, policy enforcement, and governance of the entire advertising ecosystem.
2. **Publisher Panel:** Self-service portal for website owners, mobile application developers (Android & iOS), and digital platform publishers to monetize their traffic with guaranteed transparency.
3. **Advertiser Panel:** Self-service portal for businesses, agencies, and marketing professionals to fund wallets, create and target multi-format campaigns, upload banner creatives, and measure conversions.

---

## 2. Complete Advertising Lifecycle

The platform governs the complete end-to-end digital advertising lifecycle across 8 distinct phases:

```
[Phase 1: Campaign Creation]
    Advertiser creates campaign (CPM/CPC/CPA), uploads creative posters, configures targeting & sets budget.
         │
         ▼
[Phase 2: Review & Approval]
    Super Admin reviews ad copy, landing URL, brand safety & policy compliance; approves campaign.
         │
         ▼
[Phase 3: Ad Serving & Auction]
    Publisher platform requests ad → Engine matches inventory, validates budget/targeting, computes eCPM & runs auction.
         │
         ▼
[Phase 4: Display & Viewability]
    Publisher renders sandboxed ad (Iframe / JS Tag / Flutter SDK); viewability beacon fires upon 1-sec active view.
         │
         ▼
[Phase 5: Event Tracking & Fraud Filtering]
    HMAC-signed beacons capture impressions, clicks, and conversions; multi-stage fraud filters discard invalid events.
         │
         ▼
[Phase 6: Non-Automatic Billability & Reconciliation]
    System validates traffic quality and runs reconciliation before posting verified funds from Pending to Finalized.
         │
         ▼
[Phase 7: Publisher Payouts]
    Publisher requests payout once finalized balance exceeds threshold; automated/manual disbursement with ledger proof.
         │
         ▼
[Phase 8: Advertiser Reporting]
    Advertiser receives real-time campaign performance analytics (CTR, CVR, eCPM, geo/device breakdowns, GST invoices).
```

---

## 3. Complete Platform Feature Structure

### A. Company Login – Super Admin Panel
*Complete platform administration and control*

| Module | Features |
| --- | --- |
| **Dashboard** | Revenue, impressions, clicks, users, active campaigns |
| **User Management** | Manage publishers, advertisers and employees |
| **Publisher Management** | Applications, approvals, suspension, verification |
| **Advertiser Management** | Registration, verification, account control |
| **Ad Management** | Ad review, approval, rejection, policy violations |
| **Campaign Management** | Monitor and manage all campaigns |
| **Ad Inventory** | Manage available advertising inventory |
| **Ad Formats** | Banner, native, video, interstitial, rewarded ads |
| **Ad Network** | Ad serving, targeting, distribution and optimization |
| **Revenue Management** | Platform revenue, publisher earnings, commissions |
| **Payment Management** | Publisher payouts, advertiser payments, refunds |
| **Finance & Billing** | Invoices, transactions, taxes and financial reports |
| **Fraud Detection** | Invalid clicks, impressions, bots and suspicious activity |
| **Analytics** | Platform-wide performance and reports |
| **Pricing Management** | CPM, CPC, CPA and other pricing models |
| **Commission Management** | Revenue sharing and platform charges |
| **Policy Management** | Advertising rules and compliance |
| **Support Management** | Tickets, complaints and disputes |
| **Notification Management** | Email, SMS and in-app notifications |
| **Roles & Permissions** | Super Admin, Finance, Operations, Support |
| **System Settings** | API, integrations, security and configurations |
| **Audit Logs** | User activity and administrative history |

---

#### 1. Dashboard and Analytics
- Total registered publishers (individual and business).
- Total registered advertisers (direct brands and agencies).
- Account status breakdown: Active, pending review, suspended, and terminated accounts.
- Total registered properties: Websites and mobile applications (Android/iOS).
- Total campaigns: Active, pending approval, paused, and completed campaigns.
- Real-time traffic volume: Total ad requests, filled ad requests, and delivered impressions.
- Engagement metrics: Total clicks, CTR, conversions, and conversion rate (CVR).
- Financial overview: Total gross company revenue, publisher payouts, and net platform margin.
- Revenue accounting: Dual-display of estimated unfinalized revenue versus finalized verified revenue.
- Reporting periods: Daily, weekly, monthly, quarterly, and yearly financial rollups.
- Segmentation: Real-time geographic, device type, operating system, and placement-level analytics.

#### 2. Publisher Management
- Comprehensive publisher directory with searchable account records.
- Approve or reject publisher account registrations with custom notification reasons.
- Verify publisher identity (Government ID / Passport) and business registration (GSTIN / Tax ID / Incorporation Certificate).
- Manage publisher digital properties: Websites, Android applications, and iOS applications.
- Approve or reject individual websites and applications based on platform content guidelines.
- Domain ownership verification via DNS TXT records, HTML meta tags, and root verification files.
- Live publisher traffic quality scoring (0 to 100) with automatic invalid traffic alerts.
- Monitor publisher earnings: Estimated gross revenue, verified earnings, deductions, and payout history.
- Manage publisher payment details: Bank accounts (Account Number, IFSC) and direct UPI IDs.
- Account governance: Suspend, reactivate, or permanently terminate publisher accounts.
- Granular revenue-sharing configuration: Define custom revenue-share percentages per publisher or placement.
- Complete publisher activity history: Audit trail of logins, domain submissions, and placement edits.
- Dedicated publisher complaint and support ticket resolution queue.

#### 3. Advertiser Management
- Comprehensive advertiser directory with business and agency profile tracking.
- Approve or reject advertiser account registrations.
- Business and identity verification for corporate advertisers.
- Advertiser prepaid wallet management: View real-time balances, pending credits, and spend velocity.
- Advertiser account balance adjustments with mandatory second-approver (Four-Eyes) confirmation.
- Campaign governance: Approve, reject, or request creative revisions.
- Emergency campaign suspension or termination for policy-violating advertisements.
- Comprehensive advertiser spending reports and expenditure analytics.
- Payment gateway reconciliation and refund management.
- Account restrictions: Apply spending caps, bidding limits, or placement restrictions.
- Complete advertiser activity logs and administrative audit trail.

#### 4. Campaign and Advertisement Management
- Global advertising campaign registry across all network advertisers.
- Campaign review queue: Approve, reject, or request copy/imagery modifications.
- Create company-owned house campaigns for network self-promotion.
- Manage creative formats: Responsive banners, fixed display, interstitial, rewarded video, and native.
- Manage campaign budgets: Daily pacing limits and lifetime spending caps.
- Configure minimum and maximum bids across pricing tiers.
- Multi-model pricing support: Cost Per Click (CPC), Cost Per Thousand Impressions (CPM), Cost Per Acquisition (CPA), and Cost Per View (CPV).
- Campaign scheduling: Start dates, expiration dates, and dayparting schedules.
- Geographic targeting: Country, state, and city targeting filters.
- Device and OS targeting: Desktop, mobile, tablet, Android, iOS, Windows, and macOS.
- Contextual audience and category targeting based on IAB content taxonomies.
- Campaign delivery priority tiers: High-priority direct deals, standard auction, and remnant backfill.
- Campaign controls: Pause, resume, duplicate, or terminate campaigns in real time.
- Real-time campaign delivery monitoring and budget burn rate tracking.
- Ad quality review: Detect misleading claims, copyright violations, or malicious landing pages.

#### 5. Ad Inventory and Placement Management
- Network-wide available advertising inventory dashboard.
- Standard IAB ad sizes: 300x250, 728x90, 300x600, 970x250, 160x600, 320x50, 320x100, 336x280, 250x250, and custom responsive dimensions.
- Standard ad placement template library for fast publisher onboarding.
- Responsive ad unit containers that adapt automatically to device viewports.
- Format configuration: Display banners, native in-feed, interstitial popups, and rewarded video.
- Placement-specific delivery rules: Set floor CPM prices, max ad frequency, and refresh rates.
- Contextual category directory management.
- Prohibited advertising categories: Universal blacklisting for Adult, Gambling, Tobacco, Weapons, and Malware.
- Ad rotation algorithms: Frequency capping, even pacing, and weighted rotation.
- Fallback advertisement configuration: Ensure zero blank ad slots when bids fall below floor price.
- House ad manager: Serve company promotions when third-party inventory is unfulfilled.

#### 6. Financial Management
- Platform gross revenue tracking and real-time revenue margin calculation.
- Advertiser billing management: Pre-funded wallet debits, invoicing, and tax collection.
- Publisher earnings management: Segregated tracking of estimated versus finalized earnings.
- Flexible revenue-sharing configuration (default: 70% publisher / 30% platform margin).
- Platform commission and processing fee configuration.
- Payment gateway transaction monitoring (Stripe, Razorpay, Bank Transfer, UPI).
- Publisher payout approval: Batch disbursement processing with Four-Eyes authorization.
- Manual and automated payout scheduling (Bi-weekly, Net-15, Net-30).
- Refund and chargeback management with automatic ledger clawback journal entries.
- Automated GST-compliant tax invoices and disbursement receipts.
- Applicable tax accounting: TDS (Tax Deducted at Source) and GST compliance.
- Automated double-entry ledger reconciliation: Instant verification that `Sum(Debits) == Sum(Credits)`.
- Financial statements: Profit & loss summary, balance sheet, and platform ledger statements.
- Complete transaction log: Pending, completed, refunded, and failed financial movements.
- Read-only financial audit logs preserved for 7 years to meet regulatory compliance.

#### 7. Fraud Detection and Security
- Invalid click detection: Sub-second filtering of rapid repeated clicks and premature clicks (< 400 ms).
- Bot and automated traffic detection: Headless browser detection, crawler User-Agents, and datacenter IP ranges.
- Suspicious impression detection: Zero-viewability rendering, hidden iframes, and background tab loading.
- Duplicate click and impression suppression using 256-bit HMAC verification tokens.
- Unusual traffic pattern monitoring: Sudden CTR spikes and abnormal geographic concentrations.
- IP and device risk analysis: Blacklisted VPNs, Tor exit nodes, and automated proxy networks.
- Click-spamming detection: Automated IP velocity limiting (max 2 clicks per IP/60 seconds).
- Publisher traffic quality scoring (TQS 0–100) dynamically updated per 24-hour cycle.
- Advertiser conversion fraud detection: Reject mismatched S2S postbacks and pixel stuffing.
- Automated account risk flags: Immediate system alerts when fraud thresholds are breached.
- Manual fraud investigation queue: In-depth inspection of raw request headers and client fingerprints.
- Revenue withholding: Isolate suspicious earnings in `publisher_pending` without crediting withdrawable balance.
- Fraud investigation history and incident audit trail.

#### 8. Platform Configuration
- Company profile, branding, logo, and white-label theme settings.
- Platform public URLs, CDN endpoints, and asset storage configurations.
- Publisher registration policy: Open registration vs invite-only/approval-required.
- Advertiser registration policy and mandatory KYC verification rules.
- Global commission rules and default publisher revenue-sharing percentages.
- Multi-currency configuration (primary: INR; secondary: USD, EUR, GBP).
- Minimum payment withdrawal thresholds (default: ₹100 / $25).
- Supported payout methods: Bank Wire (NEFT/RTGS/IMPS), UPI, PayPal, and Stripe.
- Supported country and geographic operational boundaries.
- Platform time zones, internationalization, and localization settings.
- Global advertising content policies and terms of service acceptance.
- Privacy compliance settings: DPDP Act (India) and GDPR cookie consent enforcement.
- Automated email and in-platform notification templates.
- API keys, developer secret management, and webhook subscription endpoints.
- Role-based access control (RBAC) permission configuration.

#### 9. Staff and Internal Administration
- Internal staff account provisioning with individual employee credentials.
- Multi-tier administrator hierarchy: Super Admin, Company Admin, and Operations Leads.
- Role-based permission assignments scoped to departmental duties:
  - Finance Team Management (ledger, payouts, tax invoices).
  - Publisher Support Management (property reviews, domain approvals, blocklists).
  - Advertiser Support Management (campaign reviews, creative audits, refunds).
  - Campaign Review Team (ad quality, policy violations, creative approvals).
  - Fraud Investigation Team (traffic quality analysis, clawbacks, suspensions).
- Immutable operational activity logs for all staff actions.
- Administrator login history with IP addresses, timestamps, and device fingerprints.
- Mandatory two-factor authentication (2FA) for administrative staff.

---

### B. Publisher Login – Publisher Dashboard
*Ad Space Owner – Website, mobile app and other ad inventory management*

| Module | Features |
| --- | --- |
| **Dashboard** | Earnings, impressions, clicks and fill rate |
| **Account Management** | Profile, business details and verification |
| **Website Management** | Add, verify and manage websites |
| **App Management** | Register and manage Android/iOS applications |
| **Ad Unit Management** | Create and configure advertising units |
| **Ad Formats** | Banner, native, video, interstitial and rewarded |
| **Ad Integration** | SDK, API, scripts and integration instructions |
| **Ad Placement** | Manage ad placement and sizes |
| **Traffic Analytics** | Visitors, impressions, clicks and geography |
| **Revenue Analytics** | Estimated and finalized earnings |
| **Performance Reports** | CPM, CPC, CTR, fill rate and eCPM |
| **Payment Management** | Payment methods and payout details |
| **Payment History** | Earnings, transactions and payout records |
| **Tax Information** | Tax details and invoices |
| **Policy Center** | Ad policies and violations |
| **Notifications** | Payment, approval and account updates |
| **Support Center** | Submit tickets and contact support |
| **Account Settings** | Security, password and preferences |

---

#### 1. Publisher Registration and Onboarding
- Individual (freelancers, bloggers) and business (media houses, app studios) registration paths.
- Two-step email and mobile OTP verification.
- Publisher profile management: Legal entity name, contact information, and billing address.
- Identity and business verification: Upload PAN card, Aadhar, GSTIN, or Certificate of Incorporation.
- Country and currency selection.
- Tax information submission: Tax residency certificates and TDS exemption declarations.
- Payment information setup: Bank IFSC and account number or UPI ID.
- Real-time account approval status tracker.
- Digital publisher monetization agreement and policy acceptance.

#### 2. Website and Application Management
- Add and manage multiple digital properties under a single account.
- Add websites (blogs, e-commerce, content portals).
- Add Android mobile applications with package ID verification.
- Add iOS mobile applications with App Store ID verification.
- Add supported progressive web apps (PWAs) and web applications.
- Domain ownership verification via 3 methods:
  1. DNS TXT record (`vistara-site-verification=...`).
  2. HTML `<meta>` tag in site `<head>`.
  3. Root verification file hosted at `/.well-known/vistara-verification.txt`.
- Application package identification: Match package name against Google Play / Apple App Store records.
- Property approval workflow with clear status indicators: `PENDING`, `VERIFIED`, `REJECTED`.
- Real-time property health and status monitoring.
- Edit, pause, or remove properties.
- Property-level configurations: Default floor prices, frequency caps, and fallback ad rules.
- Property-specific traffic and earnings analytics.

#### 3. Ad Unit Creation
- Create customizable advertising placement units.
- Automatic generation of unique, unguessable public placement IDs (`plc_...`).
- Supported ad unit formats:
  - Responsive banner advertisements (dynamically fills available container width).
  - Fixed-size banner advertisements (300x250, 728x90, 300x600, 970x250, 160x600, 320x50, 336x280).
  - Native advertisements (in-feed, recommendation widgets with matched typography).
  - Interstitial advertisements (full-screen mobile and desktop transition ads).
  - Rewarded video advertisements (opt-in video views unlocking in-app incentives).
  - In-app mobile advertisements (native banner cards).
  - Video advertisements (out-stream and in-article video).
- Placement naming and category tagging.
- Floor CPM price configuration (minimum acceptable bid in INR).
- 1-click integration code generation: Direct `<iframe>`, JS Tag, Flutter SDK, and REST cURL.
- Interactive ad unit live preview inside the dashboard.
- Instant enable/disable toggle for every ad unit.

#### 4. Ad Integration and Implementation
- Universal Website JavaScript SDK (`vistara.js` < 12 KB, asynchronous, non-blocking).
- Native Flutter SDK (`vistara_ads` package with `VistaraBannerAd` widget).
- Android SDK integration guide (Java & Kotlin).
- iOS SDK integration guide (Swift & Objective-C).
- Server-side REST API integration for custom headless environments.
- Cryptographic ad request authentication with domain origin validation.
- Test advertisement mode: Verify rendering and layout without impacting real campaign metrics or spending.
- Real-time integration status diagnostics: Live ping indicator checking if ad tags are firing.
- In-depth integration documentation with copyable boilerplate snippets.
- SDK version management and deprecation notices.

#### 5. Publisher Earnings Dashboard
- Total estimated earnings: Real-time accrued earnings subject to final fraud verification.
- Finalized earnings: Verified, locked earnings available for immediate payout withdrawal.
- Timeframe breakdown: Today's earnings, yesterday's earnings, this month's earnings, and lifetime total.
- Multi-dimensional earnings breakdown:
  - Earnings by website and mobile application.
  - Earnings by individual ad placement unit.
  - Earnings by country of origin.
  - Earnings by device type (Desktop, Mobile, Tablet).
- Revenue model breakdown: CPC revenue, CPM revenue, and CPA commissions.
- Effective CPM (eCPM) metrics: $\text{eCPM} = (\text{Total Earnings} / \text{Total Impressions}) \times 1000$.
- Revenue Per Thousand Requests (RPM).
- Transparent revenue-sharing breakdown (showing publisher 70% share vs platform 30%).

#### 6. Traffic and Performance Analytics
- Total incoming ad requests versus successful filled ad requests.
- Total served impressions versus verified viewable impressions (IAB 50% in view for 1 second).
- Total clicks and calculated Click-Through Rate (CTR).
- Platform fill rate percentage: $(\text{Filled Requests} / \text{Total Requests}) \times 100$.
- Effective CPM trendline charts.
- Itemized invalid traffic deductions: Full transparency on bot clicks or duplicate events filtered out.
- Geographic performance reports: Impressions, clicks, and revenue per country/region.
- Device reports: Breakdowns across smartphone, tablet, desktop, and smart TVs.
- Browser and OS reports: Chrome, Safari, Firefox, Edge, Android, iOS, Windows, macOS.
- Placement and creative format performance comparison.
- Flexible date-range picker with daily, weekly, and monthly aggregations.
- 1-click export of analytics reports in CSV and PDF formats.

#### 7. Payment and Withdrawal
- Bank account management: Direct bank transfer details (Account Number, Account Holder, IFSC).
- UPI payment management: Virtual Payment Address (`user@upi`).
- Minimum withdrawal threshold enforcement (₹100 / $25).
- Real-time balance breakdown: Available finalized balance vs pending estimated balance.
- Submit on-demand withdrawal requests with 1 click.
- Automatic scheduled payouts (Net-15 or Net-30 automated cycles).
- Payment history log: Transaction reference ID, disbursement date, amount, and payment method.
- Real-time payout status tracking: `REQUESTED` → `APPROVED` → `PROCESSING` → `PAID`.
- Download official payment receipts and monthly remittance statements.
- Tax and invoice records: Download annual TDS certificates and GST payout summaries.
- Instant notifications on payment execution or bank processing failures.

#### 8. Publisher Account Management
- Personal and company profile settings.
- Multi-user team management with role-based permissions (Owner, Analyst, Developer).
- Password management and security settings.
- Mandatory or optional Two-Factor Authentication (2FA) via authenticator app / SMS.
- Notification preferences: Email, SMS, and in-platform alerts for earnings, payments, and site health.
- Account security log: Track active sessions and recent login IPs.
- Policy violation notifications: Detailed warnings with affected URLs and remediation instructions.
- Traffic quality alerts: Early warnings if invalid click velocity rises.
- Integrated support ticket management with direct communication thread.
- Formal account suspension appeals submission and resolution tracker.

---

### C. Advertiser Login – Advertiser Dashboard
*Ad Campaign Owner – Campaign creation, advertising budgets and performance*

| Module | Features |
| --- | --- |
| **Dashboard** | Spend, impressions, clicks and conversions |
| **Account Management** | Personal and business profiles |
| **Advertiser Verification** | Business and identity verification |
| **Wallet Management** | Add funds and manage advertising balance |
| **Payment Management** | Payments, refunds and transaction history |
| **Campaign Management** | Create, edit, pause and manage campaigns |
| **Ad Creative Management** | Upload images, videos, text and creatives |
| **Ad Formats** | Banner, native, video, interstitial and rewarded |
| **Targeting Management** | Country, state, city, device and audience |
| **Budget Management** | Daily budget, lifetime budget and bidding |
| **Bidding Management** | CPM, CPC, CPA and other supported bidding |
| **Scheduling** | Campaign start/end dates and time scheduling |
| **Conversion Tracking** | Pixel, SDK and postback integration |
| **Analytics** | Impressions, clicks, CTR, CPC, CPM and conversions |
| **Campaign Reports** | Campaign-wise and ad-wise performance |
| **A/B Testing** | Compare creatives and campaign variations |
| **Audience Management** | Create and manage audience segments |
| **Retargeting** | Reach previous visitors where supported |
| **Billing & Invoices** | Download invoices and billing statements |
| **Notifications** | Campaign approvals, rejections and alerts |
| **Support Center** | Tickets and advertiser assistance |

---

#### 1. Advertiser Registration
- Individual marketer and corporate business registration options.
- Email verification and mobile OTP validation.
- Business profile: Company name, website URL, industry sector, and brand assets.
- Corporate identity verification: Business registration number, PAN/CIN, and GST certificate.
- Billing address configuration for tax invoicing.
- Account approval workflow.
- Acceptance of advertiser policies, community guidelines, and billing terms.

#### 2. Advertiser Wallet and Billing
- Prepaid digital wallet with instant top-up via Bank Transfer, UPI, Credit/Debit Cards, and Net Banking.
- Real-time available wallet balance and active campaign reserved budget.
- Pending payment transactions and deposit status tracker.
- Complete payment history with date, transaction reference, amount, and payment gateway ID.
- Instant download of official GST-compliant tax invoices (CGST, SGST, IGST breakdown).
- Formal refund request workflow for unspent wallet balances.
- Automatic wallet recharge rules: Auto-debit when balance falls below specified threshold.
- Low-balance automated alerts: Email and in-app warnings when wallet has < 2 days of budget remaining.
- Account-level lifetime spending limits to prevent budget overruns.
- Multi-currency wallet support (INR, USD).
- Secure, PCI-DSS compliant payment gateway integration.

#### 3. Campaign Creation and Management
- Multi-step campaign creation wizard.
- Campaign name, description, and client reference tags.
- Campaign objective selection:
  - Website traffic generation.
  - Application install promotion (deep-linking to Play Store / App Store).
  - Product promotion (e-commerce catalog).
  - Service promotion (B2B lead acquisition).
  - Brand awareness and reach.
  - Direct conversion and sales campaigns.
- Campaign schedule: Start date, end date, or continuous delivery.
- Budgeting controls: Daily pacing budget and lifetime campaign spending cap.
- Dayparting schedule: Select specific hours of the day and days of the week to display ads.
- Real-time campaign controls: Pause, resume, duplicate, or terminate campaigns.
- Clone existing campaigns with all targeting criteria preserved.

#### 4. Advertisement Creation (Creative Studio)
- Native banner image file upload directly from computer (PNG, JPG, WebP, SVG up to 5 MB).
- High-definition video advertisement upload (MP4, WebM for out-stream and interstitial video).
- Text and native ad builder: Headline (max 60 chars), description (max 150 chars), display URL, and call-to-action (CTA).
- Supported CTA buttons: "Learn More", "Shop Now", "Install App", "Sign Up", "Contact Us", "Get Quote".
- Destination landing page URL with UTM parameter tracking.
- Multi-creative variations: Run A/B split tests with multiple creative posters under one campaign.
- **Real-Time Live Banner Preview:** Interactive dual-column preview updating dynamically in the exact aspect ratio layout as copy or imagery changes.
- **1:1 Scale Device Viewport Simulator:** Test how creatives render across Desktop (1200px), Tablet (768px), and Mobile (375px) viewports before publishing.
- Version history and creative audit log.
- Submit creatives to the Super Admin review queue with policy validation checks.

#### 5. Bidding and Pricing
- Multi-model pricing support:
  - **CPC (Cost Per Click):** Pay only when a human user clicks the advertisement.
  - **CPM (Cost Per Thousand Impressions):** Pay for every thousand verified viewable impressions.
  - **CPA (Cost Per Acquisition):** Pay upon confirmed conversion event (lead, purchase, signup).
  - **CPV (Cost Per View):** Pay for completed 15-second or 30-second video views.
- Manual bidding: Set exact maximum bid per click or thousand impressions.
- Automated budget pacing: Smooth delivery across 24 hours to prevent morning budget exhaustion.
- Maximum bid ceiling: Safeguard against auction price spikes.
- Spending limits: Enforce hard stop when daily budget cap is reached.

#### 6. Audience and Targeting
- **Geographic Targeting:** Country, state, and city targeting filters.
- **Language Targeting:** Filter by user device and browser language preferences.
- **Device Targeting:** Target Desktop, Mobile Smartphones, Tablets, or Connected TVs.
- **Operating System Targeting:** Android, iOS, Windows, macOS, and Linux.
- **Browser Targeting:** Chrome, Safari, Firefox, Edge, and Opera.
- **Contextual Category Targeting:** Select publisher site categories (e.g. Technology, Finance, Health, Lifestyle).
- **Placement Exclusions:** Exclude specific publisher domains or placement slots that underperform.
- **Frequency Capping:** Limit ad exposures per user (e.g. max 3 impressions per user per 24 hours).
- **Audience Exclusions:** Suppress users who have already converted.

#### 7. Campaign Performance Analytics
- Real-time impression volume, viewable impressions, and viewability rate.
- Valid clicks, invalid click deductions, and Click-Through Rate (CTR).
- Conversion tracking: Attributed sales, signups, installs, and Conversion Rate (CVR).
- Total campaign expenditure and remaining budget.
- Cost metrics: Average CPC, effective CPM, Cost Per Acquisition (CPA), and Cost Per View (CPV).
- Delivery status indicator: Active, learning, budget-limited, or paused.
- Geographic performance heatmaps and country-level ROI breakdown.
- Device and operating system performance comparisons.
- Creative-level A/B performance reports: Identify winning headlines and banner imagery.
- Placement and publisher domain performance transparency report.
- Date-based analytics with granular time-series charts.
- Export performance reports in CSV and PDF formats.

#### 8. Advertiser Account Management
- Advertiser company profile and contact settings.
- Team member collaboration with role-based permissions (Admin, Campaign Manager, Billing Specialist).
- Billing preferences: Set primary payment methods and invoice recipients.
- Notification preferences: Campaign status updates, low-balance warnings, and performance digests.
- Real-time campaign approval and rejection notices with specific policy violation explanations.
- Budget alert triggers: Notifications at 50%, 80%, and 100% of daily spend.
- Account security: 2FA management and active login session controls.
- Integrated support ticket management.
- Refund and billing dispute request center.
- Account suspension appeals workflow.

---

### D. Shared Platform Features and Advertising Engine
*Connecting Advertiser, Publisher, and Company systems*

#### 1. Ad Serving Engine
- **Sub-80 ms Real-Time Request Processing:** High-throughput stateless architecture executing auction decisions in < 80 ms.
- **Targeting & Eligibility Matching:** Evaluates candidate campaigns against placement dimensions, geo, device, OS, schedule, and category.
- **Budget & Bid Validation:** Verifies that the advertiser's prepaid wallet has sufficient funds and the campaign daily cap is unexhausted.
- **Real-Time Auction & Ranking Engine:**
  $$\text{eCPM}_{\text{effective}} = \begin{cases} 
  \text{Bid}_{\text{CPM}} \times \text{QualityScore} \times \text{PacingMultiplier} & \text{if model is CPM} \\
  (\text{Bid}_{\text{CPC}} \times \text{pCTR} \times 1000) \times \text{QualityScore} \times \text{PacingMultiplier} & \text{if model is CPC}
  \end{cases}$$
- **Bayesian Predicted CTR ($\text{pCTR}$):**
  $$\text{pCTR} = \frac{\text{Clicks}_{\text{historical}} + \alpha}{\text{Impressions}_{\text{historical}} + \beta}$$
- **Frequency Capping:** Enforces advertiser exposure limits using hashed IP + User-Agent tracking nonces.
- **Campaign Pacing Controller:** Evenly throttles ad delivery across 24 hours to prevent premature budget exhaustion.
- **Fallback & House Ad Handling:** Seamlessly displays publisher house ads or system fallback creatives when bids fall below floor prices.
- **Ad Response Caching:** In-memory Caffeine caching for static creative metadata and placement configurations.
- **Comprehensive Logging:** High-speed asynchronous logging of incoming ad requests and auction responses.

#### 2. Revenue Calculation Engine
- **Pre-Funded Wallet Deductions:** Deducts exact spend from advertiser wallet upon validated impression or click.
- **Publisher Share Calculation:** Computes publisher revenue split based on active revenue-share percentage (default: 70%).
- **Platform Margin Calculation:** Allocates net company margin (default: 30%) directly to platform revenue.
- **Multi-Model Revenue Processing:** Native revenue calculation for CPC, CPM, CPA, and CPV campaigns.
- **Invalid Traffic Clawbacks:** Automatically reverses spend for invalid events, crediting advertiser wallets and debiting unfinalized publisher earnings.
- **Segregated Earnings Accounting:** Keeps estimated revenue in `publisher_pending` until formal reconciliation.
- **Double-Entry Ledger Postings:** Posts atomic balanced debits and credits for every financial transaction.

#### 3. Tracking and Analytics Engine
- **HMAC-SHA256 Signed Tracking Beacons:** Impression beacons (`/t/i/{token}`) and click URLs (`/t/c/{token}`) contain tamper-proof cryptographic tokens encoding `Timestamp`, `PlacementId`, `CampaignId`, `ClientIPHash`, and `Nonce`.
- **Viewability Measurement:** Implements IAB/MRC standard: ad must be >= 50% visible in the viewport continuously for at least 1 second before the viewable impression beacon fires.
- **Click Tracking & Safe Redirects:** Validates token signature, records click event, checks duplicate frequency, and redirects user to advertiser destination URL.
- **Conversion Tracking Engine:** Postback listener (`POST /t/conv`) attributing conversion events (leads, sales, installs) via 1x1 image pixels or Server-to-Server (S2S) webhooks within a 30-day attribution window.
- **Duplicate Event Suppression:** In-memory Bloom filters and database constraints prevent double-counting within a 60-second window.
- **Real-Time Analytics Aggregation:** Background roll-up workers aggregate hourly and daily performance metrics.

#### 4. Notification System
- **Multi-Channel Delivery:** Transactional emails (SMTP/SES) and real-time in-app notification center.
- **Interactive Notification Bell:** Top `AppBar` bell icon displaying dynamic unread badge counts, expandable alerts list, and mark-as-read toggles.
- **Automated Event Triggers:**
  - Registration confirmation and email verification.
  - Account KYC approval or rejection notices.
  - Property domain verification success or failure.
  - Campaign approval, rejection, or policy violation warnings.
  - Wallet top-up confirmation and low-balance warnings (< 20%).
  - Publisher withdrawal status changes (Approved, Paid, Failed).
  - Fraud detection alerts and traffic quality warnings.
  - Support ticket replies and status updates.

#### 5. Support and Dispute Management
- **Unified Support Ticketing:** Dedicated support portals for Publishers, Advertisers, and Super Admins.
- **Categorization:** Categorize tickets under `BILLING`, `PAYOUTS`, `INTEGRATION`, `POLICY`, `DISPUTE`, and `GENERAL`.
- **Priority Tiers:** Scored across `LOW`, `MEDIUM`, `HIGH`, and `URGENT`.
- **Interactive Conversation Thread:** Full chronological message history with file attachments.
- **Internal Staff Notes:** Private notes visible only to internal company administrators.
- **Dispute Resolution Tracking:** SLA tracking from ticket submission to resolution and closure.

---

### E. Common Login & Account Features
All three portals share a unified, consistent authentication system while maintaining strict role-based separation:
1. **Login with email/username and password:** Secure JWT token issuance with BCrypt encryption.
2. **Forgot password and reset password:** Secure password reset request workflow with email token verification.
3. **Email and mobile verification:** Two-step verification confirming user authenticity.
4. **Two-factor authentication (2FA):** Time-based one-time password (TOTP) support for heightened administrative security.
5. **Login activity and device history:** Comprehensive log of user IP, browser agent, location, and session timestamps.
6. **Session management and logout:** Clean stateless token invalidation and device session revocation.
7. **Profile and account settings:** Manage contact info, company details, currency preferences, and notification channels.
8. **Notification center:** Real-time in-app notification bell with unread badge count and event filtering.
9. **Account suspension and reactivation:** Immediate enforcement of account restrictions upon policy breach with formal appeal paths.
10. **Role-based access control (RBAC):** Strict authorization gates ensuring users only access their authorized portal and resources.

---

### F. Important Platform-Wide Modules (12 Core Technical Engines)
These engines form the core technical foundation connecting all three portals into a cohesive advertising business:

| Engine | Purpose |
| --- | --- |
| **Ad Server** | Deliver advertisements to publisher inventory in < 80 ms |
| **Ad Exchange** | Match advertiser campaigns with publisher inventory in real-time |
| **Ad Matching Engine** | Select relevant advertisements based on targeting and placement rules |
| **Targeting Engine** | Geographic, device, operating system, category, and audience targeting |
| **Bidding Engine** | Handle CPM, CPC, CPA and other supported bidding models with eCPM normalization |
| **Tracking Engine** | Track impressions, clicks, viewability, and conversions with HMAC tokens |
| **Fraud Detection Engine** | Identify invalid traffic, bot signatures, click spamming, and suspicious activity |
| **Revenue Engine** | Calculate advertiser costs, publisher earnings, platform commission, and ledger entries |
| **Payment Engine** | Handle deposits, payment gateways, tax invoices, and publisher payouts |
| **Reporting Engine** | Generate unified real-time and historical analytics across all dimensions |
| **Notification Engine** | Manage transactional system alerts, emails, and in-app notices |
| **API & SDK Engine** | Connect websites, mobile apps (Flutter, Android, iOS), and external systems |

---

### G. Recommended Account Hierarchy & Governance Model

```
                  [Vistara Ads Central Platform]
                                │
               ┌────────────────┴────────────────┐
               ▼                                 ▼
      [Company Super Admin]             [Shared Engines Layer]
               │                         - Ad Server & Exchange
               ▼                         - Double-Entry Ledger
        [Company Team]                   - Fraud Detection Engine
 (Finance, Ops, Policy, Support)         - Tracking & Analytics
               │                                 ▲
       ┌───────┴───────┐                         │
       ▼               ▼                         │
  [Publishers]   [Advertisers] ──────────────────┘
```

All three portals communicate through the central ad-serving, tracking, finance, and analytics engines. The Company Super Admin has full authority to manage all accounts and inspect platform health, while publishers and advertisers only access their own private data and permitted operations.

---

## 4. Additional Important Features

| Feature | Operational Purpose | Architecture & Technical Implementation |
|---|---|---|
| **Advertiser Marketplace** | Enables advertisers to browse verified publisher inventory, traffic metrics, and available ad formats. | Searchable catalog querying active publisher properties and placement inventory (`GET /api/v1/marketplace/inventory`). |
| **Publisher Inventory Marketplace** | Showcases available publisher ad slots with floor CPMs and historical viewability scores. | Exposes placement dimensions, verified domains, and category tags to qualified advertisers. |
| **Private Marketplace (PMP)** | Allows high-tier publishers to offer exclusive inventory to invite-only advertisers at premium rates. | Access-controlled auction tier filtering bids by advertiser whitelist before open auction. |
| **Direct Deals** | Facilitates negotiated fixed-CPM agreements between specific advertisers and publishers. | `direct_deals` table matching advertiser and placement IDs, bypassing open auction pricing (`/api/v1/marketplace/direct-deals`). |
| **House Advertisements** | Promotes company products or publisher self-promotions when no advertiser bid meets floor price. | Fallback campaign selector returning house creatives with zero billing when auction produces no winner. |
| **Ads.txt Management** | IAB standard declaring authorized digital sellers to prevent domain spoofing. | Native public endpoint (`GET /ads.txt`) emitting formatted seller records (`vistara.io, pub-..., DIRECT, f08c...`). |
| **App-ads.txt Management** | IAB standard declaring authorized mobile app advertising sellers for Google Play & Apple App Store. | Native public endpoint (`GET /app-ads.txt`) serving app inventory seller declarations. |
| **Sellers.json Registry** | OpenRTB supply-chain transparency specification identifying all direct and intermediary publishers. | Public JSON endpoint (`GET /sellers.json`) listing verified publisher seller entities and domains. |
| **Consent Management** | Complies with DPDP Act (India) and GDPR consent frameworks (TCF 2.2). | Ingests `gdpr_consent` strings in ad requests; suppresses personalized tracking when consent is absent. |
| **Brand Safety Engine** | Protects advertiser brands by blocking ads on inappropriate, pirated, or adult content. | Domain content classification, keyword URL filtering, and pre-serve brand safety validation. |
| **Category Blocking** | Empowers publishers to block sensitive or competitor advertiser categories from their properties. | Publisher category blocklist rules checked in auction filter (`publisher_blocklists` table). |
| **Ad Quality Review** | Detects misleading claims, scam landing pages, cloaking, and malicious payloads. | Super Admin creative review queue (`POST /api/v1/admin/review/creatives/{id}/decision`) with policy violation tagging. |
| **API Management** | Provides programmatic REST API access for large agencies and programmatic publisher platforms. | Scoped API tokens (`Bearer vads_...`) with rate limiting and automated Swagger documentation. |
| **Webhooks** | Delivers real-time event notifications to connected external systems. | HTTP POST webhooks for conversion confirmations, payout disbursements, and fraud alerts with HMAC signatures. |
| **Multi-Currency Support** | Supports advertisers and publishers transacting across international borders. | Micro-unit integer currency storage; base currency INR with real-time conversion rates for USD/EUR. |
| **Multi-Language Support** | Provides international accessibility for global publishers and advertisers. | Centralized localization strings in Flutter frontend supporting English, Hindi, and regional languages. |
| **Immutable Audit Trails** | Records all financial, administrative, and security actions for compliance. | Centralized audit log table capturing `user_id`, `action`, `entity_type`, `ip_address`, and before/after state diffs. |

---

## 5. Non-Automatic Billability & Financial Integrity Principle

> [!IMPORTANT]
> **Strict Billing Rule:** The platform **must NEVER treat clicks or impressions as automatically billable**. 
> All incoming events pass through multi-stage validation, fraud filtering, billing rules, and reconciliation before financial records are finalized.

### 5.1 Verification Workflow

```
[Raw Event Ingestion]
        │
        ▼
[Pre-Serving Filter] ──► Discard bot User-Agents & datacenter IPs (< 5ms)
        │
        ▼
[HMAC Signature Check] ──► Discard expired (> 10m) or tampered tokens
        │
        ▼
[Behavioral Heuristics] ──► Filter rapid duplicate clicks (< 60s) or premature clicks (< 400ms)
        │
        ▼
[Viewability Beacon] ──► Confirm 50% visibility for >= 1 continuous second
        │
        ▼
[Pending Ledger Hold] ──► Post to Account 2003 (PUBLISHER_PENDING). Funds CANNOT be withdrawn.
        │
        ▼
[7-Day Fraud Grace Period] ──► Offline IVT anomaly scanning & advertiser dispute window
        │
        ▼
[Earnings Finalization] ──► Admin/Cron reconciliation moves verified funds to Account 2004 (PUBLISHER_AVAILABLE)
        │
        ▼
[Payout Authorized] ──► Publisher can now withdraw finalized funds via Bank/UPI
```

### 5.2 Double-Entry Chart of Accounts

| Account Code | Account Name | Type | Description |
|---|---|---|---|
| **1001** | `PAYOUT_CLEARING` (Bank Asset) | Asset | Real cash held in platform bank accounts / payment gateway escrow. |
| **2001** | `ADVERTISER_BALANCE` (Prepaid Wallet) | Liability | Customer prepaid funds deposited by advertisers. |
| **2002** | `ADVERTISER_RESERVED` | Liability | Funds held in escrow for active in-flight ad campaigns. |
| **2003** | `PUBLISHER_PENDING` (Estimated Earnings) | Liability | Estimated publisher earnings pending fraud verification; non-withdrawable. |
| **2004** | `PUBLISHER_AVAILABLE` (Finalized Payable) | Liability | Verified publisher earnings unlocked for payout withdrawal. |
| **3001** | `GROSS_AD_SPEND` | Revenue | Total gross advertising expenditure recognized. |
| **3002** | `PLATFORM_REVENUE` (Company Margin) | Revenue | Net platform commission (default: 30% of spend). |

---

## 6. System Architecture & Technical Stack

```
                               [Client Tier]
        ┌─────────────────────────────┼─────────────────────────────┐
        │                             │                             │
[Flutter Web / Mobile App]   [Publisher Website]           [Mobile Apps]
(Admin / Pub / Adv Shell)    (Async JS Tag / Iframe)    (Flutter Mobile SDK)
        │                             │                             │
        └─────────────────────────────┼─────────────────────────────┘
                                      │ HTTPS
                                      ▼
                    [Edge Reverse Proxy / Load Balancer]
                                      │
        ┌─────────────────────────────┴─────────────────────────────┐
        │                                                           │
        ▼                                                           ▼
[Ad Serving & Tracking Gateway]                    [Core REST Application Service]
(Stateless Spring Boot 3 Engine)                   (Spring Boot Management API)
 - /serve/v1/ad (Auction Engine)                    - /api/v1/admin/**
 - /serve/v1/ad/frame (Direct Embed)                - /api/v1/publisher/**
 - /t/i/* & /t/c/* (HMAC Tracking)                  - /api/v1/advertiser/**
 - /api/v1/marketplace/**                           - Spring Security (JWT / RBAC)
 - Caffeine In-Memory Cache                         - Double-Entry Ledger Service
        │                                                           │
        └─────────────────────────────┬─────────────────────────────┘
                                      │
                                      ▼
                    [Persistence & Data Layer - Neon DB]
                     - PostgreSQL 16 (Relational Engine)
                     - Double-Entry Financial Ledger
                     - Flyway Automated Migrations (V1, V2, V3)
                     - HikariCP Connection Pool
```

### Technology Matrix
- **Backend Language & Framework:** Java 21 / 25, Spring Boot 3.3.5.
- **Security & Cryptography:** Spring Security 6, JJWT, HMAC-SHA256, BCrypt (Cost 12).
- **Database Engine:** Neon PostgreSQL 16 with HikariCP connection pooling.
- **Database Migrations:** Flyway Database Versioning (`V1__init_schema.sql`, `V2__features_expansion.sql`, `V3__marketplace_support_notifications.sql`).
- **Frontend Architecture:** Flutter 3.x, Responsive Material 3, Clean Architecture.
- **Web Tag & Embeds:** Pure vanilla JavaScript tag (11 KB), Sandboxed `<iframe>` direct renderer.

---

## 7. Comprehensive API Endpoint Directory

All endpoints are versioned under `/api/v1` and `/serve/v1`, secured via JWT Bearer authentication, HMAC signatures, or public gateway filters.

### 7.1 Authentication & Profile
- `POST /api/v1/auth/register` – Register new Publisher, Advertiser, or Staff user.
- `POST /api/v1/auth/login` – Authenticate with email/password and obtain JWT access token.
- `GET /api/v1/auth/me` – Retrieve authenticated user profile and roles.

### 7.2 Ad Serving & Event Tracking Gateway (Public Low-Latency)
- `POST /serve/v1/ad` – Main ad request endpoint for JS tag and Flutter SDK; executes auction and returns winner payload.
- `GET /serve/v1/ad/frame` – Direct HTML iframe renderer for zero-JavaScript CMS integration.
- `GET /t/i/{token}` – HMAC signed impression tracking beacon endpoint.
- `GET /t/c/{token}` – HMAC signed click tracking endpoint with automatic landing URL redirect.
- `POST /t/conv` – Conversion tracking pixel and S2S postback listener.

### 7.3 Publisher Management APIs
- `GET /api/v1/publisher/properties` – List all registered websites and apps.
- `POST /api/v1/publisher/properties` – Register new website or app.
- `POST /api/v1/publisher/properties/{id}/verify` – Trigger DNS/Meta-tag verification.
- `GET /api/v1/publisher/properties/{id}/placements` – List placement slots for property.
- `POST /api/v1/publisher/placements` – Create new placement slot.
- `GET /api/v1/publisher/placements/{id}/code` – Fetch integration code snippets (Iframe, JS tag, Flutter SDK, cURL).
- `GET /api/v1/publisher/earnings` – Retrieve finalized vs estimated earnings breakdown.
- `GET /api/v1/publisher/withdrawals` – List payout requests and historical disbursements.
- `POST /api/v1/publisher/withdrawals` – Submit new withdrawal request (enforcing min ₹100 threshold).
- `GET /api/v1/publisher/blocklists` & `POST /api/v1/publisher/blocklists` – Manage category and domain blocking.
- `GET /api/v1/publisher/payout-methods` & `POST /api/v1/publisher/payout-methods` – Manage Bank / UPI accounts.

### 7.4 Advertiser Management APIs
- `GET /api/v1/advertiser/profile` – Retrieve advertiser wallet balance and spending limits.
- `POST /api/v1/advertiser/topups` – Add funds to advertiser wallet balance.
- `GET /api/v1/advertiser/campaigns` & `POST /api/v1/advertiser/campaigns` – Manage campaigns.
- `POST /api/v1/advertiser/campaigns/{id}/pause` & `resume` – Campaign delivery control.
- `GET /api/v1/advertiser/campaigns/{id}/creatives` – List creatives for campaign.
- `POST /api/v1/advertiser/creatives` – Submit new creative banner.
- `POST /api/v1/advertiser/creatives/upload` – Direct banner image file upload (PNG, JPG, WebP, SVG).
- `GET /api/v1/advertiser/invoices` – List GST billing invoices.
- `GET /api/v1/advertiser/conversions` & `POST /api/v1/advertiser/conversions` – Manage tracking pixels.

### 7.5 Super Admin & Governance APIs
- `GET /api/v1/admin/platform/overview` – High-level aggregate platform revenue, publishers, advertisers, and impressions.
- `GET /api/v1/admin/review/properties` & `POST /api/v1/admin/review/properties/{id}/decision` – Property approvals.
- `GET /api/v1/admin/review/campaigns` & `POST /api/v1/admin/review/campaigns/{id}/decision` – Campaign approvals.
- `GET /api/v1/admin/review/creatives` & `POST /api/v1/admin/review/creatives/{id}/decision` – Creative ad quality review.
- `GET /api/v1/admin/ledger/reconciliation` – Real-time double-entry trial balance sheet (`Sum(Debits) == Sum(Credits)`).
- `POST /api/v1/admin/finance/finalize-earnings` – Non-automatic billability batch reconciliation moving pending to finalized.
- `GET /api/v1/admin/payouts` & `POST /api/v1/admin/payouts/{id}/mark-paid` – Payout approval and disbursement.
- `GET /api/v1/admin/fraud/alerts` & `POST /api/v1/admin/fraud/alerts/{id}/resolve` – Fraud alert investigation queue.
- `GET /api/v1/admin/config` & `POST /api/v1/admin/config` – Platform system configuration.
- `GET /api/v1/admin/categories` & `POST /api/v1/admin/categories` – Taxonomy and prohibited category management.

### 7.6 Marketplace & Transparency APIs
- `GET /ads.txt` – Standard IAB authorized digital sellers file.
- `GET /app-ads.txt` – Standard IAB mobile app authorized sellers file.
- `GET /sellers.json` – OpenRTB seller transparency registry.
- `GET /api/v1/marketplace/inventory` – Publisher inventory marketplace (browse placements and formats).
- `GET /api/v1/marketplace/direct-deals` & `POST /api/v1/marketplace/direct-deals` – Negotiated direct deals.

### 7.7 Support & Notification APIs
- `GET /api/v1/support/tickets` & `POST /api/v1/support/tickets` – Support tickets.
- `GET /api/v1/support/tickets/{id}/messages` & `POST /api/v1/support/tickets/{id}/reply` – Ticket conversation threads.
- `GET /api/v1/notifications` – Retrieve user notifications.
- `GET /api/v1/notifications/unread-count` – Real-time unread alert count.
- `POST /api/v1/notifications/{id}/read` – Mark notification as read.

---

## 8. Automated Testing & Verification Suite

| Test Suite | Command | What It Proves |
|---|---|---|
| **Ledger & Integration Suite** | `cd backend; mvn test` | Verifies double-entry ledger balance (`Debits == Credits`), Flyway V1-V3 schema migrations, auction selection, and fraud event clawback. |
| **Frontend Static Analysis** | `cd frontend; flutter analyze` | 100% clean Dart code: zero compiler warnings, zero lint errors, and correct null safety. |
| **Frontend Widget & UI Tests** | `cd frontend; flutter test` | Verifies multi-portal authentication routing, live ad preview rendering, and 1-click clipboard code copy. |

---

*End of Master Product Requirements Document (PRD).*
