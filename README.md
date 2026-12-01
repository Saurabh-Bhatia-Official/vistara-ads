# Vistara Ads - Independent Ad Monetization Platform

Implementation of [prd.md](prd.md) (Version 1.0).

## System Architecture

Vistara Ads is built from scratch without any 3rd party ad networks:
- **Backend:** Java Spring Boot 3 (Java 21/25, Spring Security with JWT, JPA/Hibernate, Flyway, Caffeine Cache)
- **Database:** Neon PostgreSQL (with dual H2 in-memory mode for zero-dependency local development)
- **Media Storage:** ImageKit.io CDN (`ImageKitPosterStorageService`) with local disk fallback (`LocalPosterStorageService`)
- **Deployment & CI/CD:** Vercel (Flutter Web), Render (`backend/Dockerfile` & `render.yaml`), and GitHub Actions (`.github/workflows/ci.yml`, `.github/workflows/cd.yml`) supporting Windows, Linux, macOS, iOS, Android, and Web. See [docs/INFRASTRUCTURE_AND_DEPLOYMENT.md](docs/INFRASTRUCTURE_AND_DEPLOYMENT.md).
- **Frontend:** Flutter multiplatform responsive app supporting 3 roles:
  - **Publisher Portal:** Property verification, placements, ad snippets (JS & Flutter SDK), real-time & finalized earnings, payouts.
  - **Advertiser Portal:** Campaign lifecycle (CPM/CPC), creative management, balance top-ups, performance reports.
  - **Super Admin Portal:** Property/campaign approval queues, revenue-share configuration (default 68%/32%), payout execution, fraud alert triage, and double-entry ledger reconciliation.
- **Serving & Tracking:**
  - `/serve/v1/ad`: Low-latency auction engine, eCPM ranking, floor price reserve check, HMAC-SHA256 signed tracking tokens.
  - `/t/i/{token}`: Viewable impression beacon, viewability verification, ledger settlement.
  - `/t/c/{token}`: Click fraud filtering, ledger settlement, redirect to landing URL.
- **Web Ad Tag (`tag/vistara.js`):** Lightweight async loader rendering sandboxed iframes with IntersectionObserver viewability triggers.

---

## Quick Start Guide

### 1. Run the Spring Boot Backend

```bash
cd backend
mvn spring-boot:run
```

- API Base URL: `http://localhost:8088`
- Swagger UI / OpenAPI 3: `http://localhost:8088/swagger-ui.html`
- Default Super Admin credentials:
  - Email: `admin@vistara.io`
  - Password: `Admin@12345`

### 2. Run the Flutter Multi-Portal Frontend

```bash
cd frontend
flutter run -d chrome  # or windows / macos / android / ios
```

The frontend includes a top-bar **Role Switcher** that lets you instantly switch personas between:
- Super Admin (`admin@vistara.io`)
- Demo Publisher (`publisher@demo.com`)
- Demo Advertiser (`advertiser@demo.com`)

### 3. Test Web Ad Tag Integration

Open [tag/demo.html](tag/demo.html) in your browser (or serve it via a static file server) while the backend is running to see live banner rendering and impression/click tracking.

---

## Test Verification

Run all test suites:

- **Backend Integration Tests (Ledger Invariants, Auction, HMAC Tokens, Security):**
  ```bash
  cd backend
  mvn test
  ```
- **Flutter Widget Tests:**
  ```bash
  cd frontend
  flutter test
  ```
