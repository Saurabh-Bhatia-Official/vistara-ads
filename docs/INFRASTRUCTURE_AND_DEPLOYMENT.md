# Vistara Ads – Infrastructure, Cloud Storage & Deployment Guide

This document describes the production infrastructure stack for **Vistara Ads**:
- **Database:** **Neon PostgreSQL** (serverless PostgreSQL with Flyway schema migrations)
- **Media / Poster Storage:** **ImageKit.io** CDN (advertiser creative banners & promotional posters)
- **Deployment / Hosting:** **Vercel** *(manual deployment details section below to be filled in)*

---

## 1. Architecture Overview

```text
+---------------------------+        HTTPS / REST        +-----------------------------------+
|  Flutter Web / App Client | -------------------------> |  Spring Boot 3 Backend (Port 8088)|
|  (Vercel / Local)         |                            |  - JWT Auth & RBAC                |
+---------------------------+                            |  - Ad Serving & Tracking Engine   |
                                                         |  - Double-Entry Ledger            |
                                                         +-----------------+-----------------+
                                                                           |
                                            +------------------------------+------------------------------+
                                            |                                                             |
                                            v                                                             v
                           +---------------------------------+                         +----------------------------------+
                           |   Neon PostgreSQL (neon profile)|                         |   ImageKit.io CDN Storage        |
                           |   - Pooled TLS connection       |                         |   - Upload API v1 (Basic Auth)   |
                           |   - Flyway migrations (V1..V6)  |                         |   - Folder: /vistara/            |
                           |   - Hibernate validate mode     |                         |     advertiser_posters           |
                           +---------------------------------+                         +----------------------------------+
```

---

## 2. Database: Neon PostgreSQL

The backend connects to **Neon PostgreSQL** using the `neon` Spring profile defined in `backend/src/main/resources/application.yml` (`spring.profiles.active: ${SPRING_PROFILES_ACTIVE:neon}`).

### Connection Details & Environment Variables
| Setting | Environment Variable | Default / Configured Value |
|---|---|---|
| Active Spring Profile | `SPRING_PROFILES_ACTIVE` | `neon` |
| JDBC URL | `NEON_DATABASE_URL` | `jdbc:postgresql://ep-lingering-wildflower-bisjy6n0-pooler.c-5.ap-southeast-1.aws.neon.tech:5432/neondb?sslmode=require&channelBinding=require` |
| Username | `NEON_DATABASE_USER` | `neondb_owner` |
| Password | `NEON_DATABASE_PASSWORD` | Configured in `application.yml` (override via env var in production) |
| Dialect | — | `org.hibernate.dialect.PostgreSQLDialect` |
| Schema Validation | — | `spring.jpa.hibernate.ddl-auto: validate` |

### Migrations & Connection Pooling
- **Flyway Migrations:** Located in `backend/src/main/resources/db/migration/` (`V1__init_schema.sql` through `V6__publisher_api_token.sql`), executed automatically on startup against Neon (`baseline-on-migrate: true`).
- **HikariCP Pool Settings (Neon Pooler):**
  - `maximum-pool-size: 10`
  - `minimum-idle: 1`
  - `idle-timeout: 300000` (5 minutes)
  - `connection-timeout: 30000` (30 seconds to accommodate Neon compute wake-up)
- **Local In-Memory Fallback (`dev` profile):** Pass `-Dspring-boot.run.profiles=dev` (or set `SPRING_PROFILES_ACTIVE=dev`) to use H2 in PostgreSQL compatibility mode without connecting to Neon.

> **DNS Note:** Ensure your runtime environment's DNS resolver can resolve `*.aws.neon.tech` (e.g., `8.8.8.8` or `1.1.1.1` if a local/ISP DNS server refuses the query).

---

## 3. Creative Asset Storage: ImageKit.io

Advertiser posters and display banners are stored in **ImageKit.io** via the pluggable `PosterStorageService` interface (`backend/src/main/java/com/vistara/ads/storage/`).

### Implementation Components
- **Interface:** `com.vistara.ads.storage.PosterStorageService`
- **Active Cloud Implementation:** `com.vistara.ads.storage.ImageKitPosterStorageService`
  - Activated when `vistara.storage.provider=imagekit` (default).
  - Uploads binary/base64 images via `POST https://upload.imagekit.io/api/v1/files/upload` using HTTP Basic Auth (`privateKey:`).
  - Stores assets in the ImageKit folder `/vistara/advertiser_posters` with `useUniqueFileName=true`.
  - Returns the full CDN URL (`https://ik.imagekit.io/...`), which is saved in `Creative.imageUrl`.
  - Supports deletion via `GET /v1/files` + `DELETE /v1/files/{fileId}` on `https://api.imagekit.io/v1`.
- **Local Fallback Implementation:** `com.vistara.ads.storage.LocalPosterStorageService`
  - Activated when `vistara.storage.provider=local` (stores files under `uploads/advertiser_posters/`).

### API Endpoints
- `POST /api/v1/advertiser/creatives/upload`
  - Accepts either `multipart/form-data` (`file`) or JSON (`{ "base64": "...", "filename": "..." }`).
  - Response `data` fields: `url` (ImageKit CDN URL), `filename`, `folder` (`/vistara/advertiser_posters`), `storageType` (`IMAGEKIT`).
- `GET /api/v1/advertiser/creatives/imagekit-auth`
  - Returns HMAC-SHA1 client-side upload authentication parameters (`token`, `expire`, `signature`, `publicKey`) for authenticated `ROLE_ADVERTISER` / `ROLE_SUPER_ADMIN` sessions.

### Environment Variables
| Setting | Environment Variable | Default / Configured Value |
|---|---|---|
| Storage Provider | `VISTARA_STORAGE_PROVIDER` | `imagekit` (`imagekit` or `local`) |
| ImageKit Public Key | `IMAGEKIT_PUBLIC_KEY` | Configured in `application.yml` (`public_...`) |
| ImageKit Private Key | `IMAGEKIT_PRIVATE_KEY` | Configured in `application.yml` (`private_...`) |
| Upload Endpoint | — | `https://upload.imagekit.io/api/v1/files/upload` |
| Target Folder | — | `/vistara/advertiser_posters` |

---

## 4. Vercel Deployment (Flutter Web)

The Flutter Web application is configured for **Vercel** via `frontend/vercel.json` (SPA rewrite rules + security headers) and `--dart-define=API_BASE_URL=...` in `frontend/lib/core/api_service.dart`.

| Field | Value |
|---|---|
| **Vercel Project Name** | `vistara-ads` |
| **Vercel Project ID (`VERCEL_PROJECT_ID`)** | `prj_1ZaqmqaqxBA6AMDFzCIvKnL9NmM6` |
| **Vercel Team / Org ID (`VERCEL_ORG_ID`)** | `team_EeQkm4ndW2sn1m8yn8lkcVjo` (`saurabh-bhatias-projects-ee3334ed`) |
| **Frontend Production URL** | `https://vistara-ads.vercel.app` |
| **Backend API Base URL** | `https://vistara-ads-backend.onrender.com/api/v1` (or your Render URL) |
| **Custom Domain (Optional)** | `<ADD_CUSTOM_DOMAIN>` |

### Building & Deploying Flutter Web Locally
```powershell
cd frontend
flutter build web --release --dart-define=API_BASE_URL=https://vistara-ads-backend.onrender.com/api/v1
Copy-Item vercel.json build/web/vercel.json
```

---

## 5. Render Deployment (Spring Boot Backend)

The Spring Boot backend is containerized for **Render** via:
- [`backend/Dockerfile`](../backend/Dockerfile) (multi-stage Maven + Eclipse Temurin JRE 21 Alpine image listening on `${PORT:-8088}`)
- [`render.yaml`](../render.yaml) (Render Blueprint configuring `vistara-ads-backend` with `/actuator/health` health checks and Neon + ImageKit env vars)

### Render Environment Variables Checklist
Configure these in Render Service **Environment** (or when importing `render.yaml` Blueprint):
- `SPRING_PROFILES_ACTIVE=neon`
- `NEON_DATABASE_URL`, `NEON_DATABASE_USER`, `NEON_DATABASE_PASSWORD`
- `VISTARA_STORAGE_PROVIDER=imagekit`, `IMAGEKIT_PUBLIC_KEY`, `IMAGEKIT_PRIVATE_KEY`
- `VISTARA_PUBLIC_BASE_URL=https://<your-render-service>.onrender.com`
- `VISTARA_CORS_ALLOWED_ORIGINS=https://vistara-ads.vercel.app,https://*.vercel.app`
- `VISTARA_JWT_SECRET`, `VISTARA_HMAC_SECRET`

---

## 6. GitHub Actions CI/CD & Multi-Platform Matrix

Two automated workflows are configured under `.github/workflows/`:
1. **[`.github/workflows/ci.yml`](../.github/workflows/ci.yml)** (Push / PR to `main`):
   - **Backend:** Java 21 `mvn test -B` + `mvn package` + `backend/Dockerfile` build verification.
   - **Frontend Verification:** `flutter analyze` + `flutter test`.
   - **Multi-Platform Builds:** Web (`flutter build web --release`), Android (`flutter build apk --release`), Linux (`flutter build linux --release`), Windows (`flutter build windows --release`), macOS (`flutter build macos --release`), and iOS (`flutter build ios --release --no-codesign`).
2. **[`.github/workflows/cd.yml`](../.github/workflows/cd.yml)** (Push / merge to `main` & `v*` tags):
   - Runs pre-deploy verification (`mvn test`, `flutter analyze`, `flutter test`).
   - Triggers **Render** deployment via `RENDER_DEPLOY_HOOK_URL` secret.
   - Builds Flutter Web and deploys to **Vercel** via `VERCEL_TOKEN`, `VERCEL_ORG_ID`, and `VERCEL_PROJECT_ID` secrets.
   - Reads [`VERSION`](../VERSION) and [`CHANGELOG.md`](../CHANGELOG.md) to create annotated `v<VERSION>` tags and GitHub Releases.

### Required GitHub Repository Secrets & Variables
- **Secrets:** `VERCEL_TOKEN`, `VERCEL_ORG_ID` (`team_EeQkm4ndW2sn1m8yn8lkcVjo`), `VERCEL_PROJECT_ID` (`prj_1ZaqmqaqxBA6AMDFzCIvKnL9NmM6`), `RENDER_DEPLOY_HOOK_URL`
- **Variables:** `BACKEND_API_URL` (e.g. `https://vistara-ads-backend.onrender.com/api/v1`), `BACKEND_HEALTH_URL` (e.g. `https://vistara-ads-backend.onrender.com/actuator/health`)
