# Running Vistara Ads - Step-by-Step Guide

This guide explains how to start and test all components of the Vistara Ads platform from the project root folder.

---

## 1. Prerequisites

Ensure you have the following installed on your system:
- **Java JDK 21+** (JDK 25 installed)
- **Apache Maven 3.9+**
- **Flutter SDK 3.x+**
- A modern web browser (Google Chrome or Microsoft Edge)

---

## 2. Step 1: Start the Spring Boot Backend

The backend runs on port `8088` by default (configurable via `PORT` environment variable). It includes Flyway database migrations, double-entry financial ledger, ad auction engine, and security filter chains.

### In Local Development Mode (Default with H2 Database):
No external database installation is required; an in-memory PostgreSQL-compatible database starts automatically.

Open PowerShell or terminal in the project root:

```powershell
cd backend
mvn spring-boot:run
```

Once started, the backend exposes:
- **API Base URL:** `http://localhost:8088/api/v1`
- **Interactive Swagger / OpenAPI Docs:** [http://localhost:8088/swagger-ui.html](http://localhost:8088/swagger-ui.html)
- **Health Check Endpoint:** `http://localhost:8088/actuator/health`

### Connecting to Cloud Neon PostgreSQL (Default `neon` Profile):
The `neon` profile is active by default in `backend/src/main/resources/application.yml` (overridable via `SPRING_PROFILES_ACTIVE`, `NEON_DATABASE_URL`, `NEON_DATABASE_USER`, and `NEON_DATABASE_PASSWORD`):

```powershell
cd backend
mvn spring-boot:run
```

To run with the local in-memory H2 database (`dev` profile) instead:

```powershell
cd backend
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

### Creative Poster Storage (ImageKit.io CDN):
Uploaded creative banners (`/api/v1/advertiser/creatives/upload`) use **ImageKit.io** (`vistara.storage.provider=imagekit`, overridable via `VISTARA_STORAGE_PROVIDER=local`, `IMAGEKIT_PUBLIC_KEY`, and `IMAGEKIT_PRIVATE_KEY`). Client-side upload auth parameters are available at `GET /api/v1/advertiser/creatives/imagekit-auth`.

---

## 3. Step 2: Run the Flutter Multi-Portal Frontend

The Flutter application provides role-based management shells for **Publishers**, **Advertisers**, and **Super Admins**.

Open a new terminal window in the project root:

```powershell
cd frontend
flutter run -d chrome
```

*(Tip: You can also run it as a Windows desktop application by specifying `flutter run -d windows`)*.

### Authentication: Login & Sign Up Features

The frontend includes a full-featured authentication screen with tabbed **Sign In** and **Create Account**:
- **Sign In Tab:**
  - Email & password validation with eye visibility toggle.
  - "Remember me" option and "Forgot Password?" dialog.
  - 1-click **Instant Demo Login** chips for rapid testing (`Super Admin`, `Publisher`, `Advertiser`).
- **Create Account (Sign Up) Tab:**
  - Full Name & email validation.
  - Interactive **Account Type Selection**: Choose between **Publisher** (`ROLE_PUBLISHER` - monetize digital properties) and **Advertiser** (`ROLE_ADVERTISER` - run campaigns).
  - Company/publication name, password criteria (min 6 chars), and password match verification.
  - Terms of Service & Privacy Policy agreement check.
  - Automatically signs in and takes the user to their respective dashboard upon registration.
- **Sign Out:** Click the logout icon in the top-right `AppBar` to return to the sign-in screen at any time.

### Demo User Accounts

| Role | Email | Password | What You Can Do |
|---|---|---|---|
| **Super Admin** | `admin@vistara.io` | `Admin@12345` | Approve properties & campaigns, review double-entry ledger balance, configure commission rules, inspect fraud alerts |
| **Publisher** | `publisher@demo.com` | `Demo@12345` | Add & verify domains, create placement slots, view estimated vs finalized earnings, get ad tags |
| **Advertiser** | `advertiser@demo.com` | `Demo@12345` | Create campaigns (CPM/CPC), upload banner creatives, top up wallet balance |

---

## 4. Step 3: Test Web Ad Serving & Tracking (Ad Tag Demo)

To test the JavaScript tag rendering ads in sandboxed iframes with live viewability beacon and click tracking:

1. Ensure the backend is running (`http://localhost:8088`).
2. Open `tag\demo.html` directly in your browser:
   - Double-click `tag\demo.html` or run:
     ```powershell
     Start-Process "tag\demo.html"
     ```
3. The page will load `tag\vistara.js`, request a matched ad from `http://localhost:8088/serve/v1/ad`, render the banner in an iframe, and fire the HMAC-signed impression beacon upon 1-second viewability.

---

## 5. Publishing Different Types of Posters, Banner File Upload & Live Preview

### A. Publishing Different Types of Posters & Uploading Banners (Advertiser Persona)
1. In the Flutter App, switch to the **Advertiser** persona.
2. Under **Campaigns**, select or launch an active campaign.
3. Go to **Creatives & Posters** and click **Publish Creative Poster**.
4. In the dialog:
   - **Preset Sizes Available:**
     - `Medium Rectangle (300 x 250)` - Standard sidebar rectangle
     - `Leaderboard Banner (728 x 90)` - Desktop top/bottom banner
     - `Half-Page Poster (300 x 600)` - High-impact side tower poster
     - `Billboard Poster (970 x 250)` - Full-width high-visibility billboard
     - `Wide Skyscraper (160 x 600)` - Vertical skyscraper
     - `Mobile Leaderboard (320 x 50)` - Mobile sticky header/footer banner
     - `Large Mobile Banner (320 x 100)` - Mobile large banner
     - `Large Rectangle (336 x 280)` - In-article rectangle
     - `Square Poster (250 x 250)` - Square grid ad
     - `Custom Dimensions` - Any custom width and height
   - **Banner Image Upload Options:**
     - **Direct Device File Upload:** Click **"Choose Banner File (PNG, JPG, WebP, SVG)"** to select an image directly from your local computer. It automatically uploads to the backend (`/api/v1/advertiser/creatives/upload`) and generates a live CDN URL.
     - **1-Click Sample Templates:** Select from curated presets (*Tech & Cloud*, *Consumer Tech & Audio*, *Fashion & Apparel*, *Fintech & Wealth*, *Travel & Resorts*) with auto-populated copy and high-res imagery.
     - **Direct Image URL:** Enter any external CDN or image link.
   - **Live Real-Time Preview (Right Column):**
     - As you type your headline, description, switch sizes, or upload an image, the banner renders in real-time in the exact aspect ratio layout.
   - Click **Publish Creative Poster** to launch the creative.

### B. Live Banner Preview & Copy Code Snippet (Creative List)
1. In the creatives list:
   - Click **"Copy Code Snippet"** on any creative card to copy the ready-to-embed `<iframe>` code directly to your clipboard in 1 click.
   - Click **"Live Preview"** to open an interactive simulation window:
     - Displays the creative in 1:1 true scale resolution.
     - Switch between **Desktop (1200px)**, **Tablet (768px)**, and **Mobile (375px)** simulated browser frames to see responsive placement behavior.
     - Click **"Copy Code Snippet"** directly inside the preview modal.
     - View destination URLs and test click redirects.

### C. Creating Ad Placement Slots & 1-Click Code Snippets (Publisher Persona)
1. Switch to the **Publisher** persona.
2. Under **Placements**, click **New Placement Slot**.
3. Pick the matching poster size preset (or enter custom dimensions) and set the floor CPM bid.
4. On any placement card:
   - Click **"Copy Code Snippet"** to instantly copy the primary `<iframe>` embed code to your clipboard.
   - Click **"All Snippets"** to view and copy all 4 integration choices:
     - **Tab 1: Direct `<iframe>`** - Zero setup. Embed into WordPress, Wix, Webflow, Shopify, or static HTML. Auto-tracks impressions and clicks.
     - **Tab 2: HTML + JS Tag** - Asynchronous tag (`<div class="vistara-ad" ...></div><script ...></script>`).
     - **Tab 3: Flutter SDK** - Native `VistaraBannerAd` widget for mobile and Flutter web apps.
     - **Tab 4: REST cURL** - Server-side / API command to fetch raw JSON creative payloads.
5. In **Conversion Tracking** (`Advertiser -> Conversions`), each conversion action now includes a **"Copy Pixel Snippet"** button for 1-click clipboard copy.

---

## 6. Support Tickets, Real-Time Notifications & IAB Transparency

### A. Support & Dispute Ticketing System
All platform roles (Advertiser, Publisher, Super Admin) can access the unified support ticketing workflow:
1. Navigate to **Support & Disputes** from the side navigation rail or bottom navigation bar.
2. Click **"New Ticket"** to submit a support query, technical issue, or billing dispute.
3. Select Priority (`LOW`, `MEDIUM`, `HIGH`, `URGENT`) and Category (`BILLING`, `DISPUTE`, `INTEGRATION`, `POLICY`, `GENERAL`).
4. Click **"View Conversation"** on any ticket to view chronological messages, reply in real time, or update ticket status.

### B. Notification Center
- An interactive notification bell icon in the top `AppBar` displays real-time unread alert count badges.
- Click the bell to open the notification center dialog, view event details (campaign approvals, payout completions, fraud warnings), and mark notifications as read.

### C. Public IAB Transparency Standards
The backend serves authorized digital advertising transparency endpoints natively:
- **`GET /ads.txt`**: Standard publisher domain authorized digital sellers file.
- **`GET /app-ads.txt`**: Authorized digital sellers list for mobile applications.
- **`GET /sellers.json`**: Direct and reseller publisher transparency inventory index.

---

## 7. Running Automated Tests

Run the full integration test suites to verify that ledger invariants, auction mechanics, and frontend components remain green:

### Backend Tests (Integration, Auction, HMAC & Double-Entry Ledger):
```powershell
cd backend
mvn test
```

### Frontend Widget Tests:
```powershell
cd frontend
flutter test
```
