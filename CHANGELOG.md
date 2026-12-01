# Changelog

All notable changes to **Vistara Ads** will be documented in this file.
The format follows [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-02
### Added
- Spring Boot 3.3.5 backend with JWT auth, RBAC (Super Admin, Publisher, Advertiser), Double-Entry Ledger, Ad Serving Engine, HMAC Tracking, Fraud Detection, Marketplace, Support Tickets, and Notifications.
- Neon PostgreSQL (`neon` profile) with Flyway migrations (`V1`–`V6`) and H2 (`dev` profile) fallback.
- ImageKit.io CDN poster storage (`ImageKitPosterStorageService`) with client-side upload auth endpoint and local storage fallback.
- Cross-platform Flutter 3.x frontend supporting Web, Android, iOS, Windows, macOS, and Linux with configurable `API_BASE_URL` (`--dart-define`).
- Render Docker deployment (`backend/Dockerfile`, `render.yaml`) and Vercel SPA configuration (`frontend/vercel.json`).
- Multi-platform GitHub Actions CI/CD pipelines (Windows, Linux, macOS, iOS, Android, Web, Backend, Release versioning, Vercel, and Render).
