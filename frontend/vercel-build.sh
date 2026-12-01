#!/usr/bin/env bash
set -euo pipefail

export PATH="$PWD/.flutter-sdk/bin:$PATH"
API_URL="${API_BASE_URL:-https://vistara-ads-backend.onrender.com/api/v1}"

flutter pub get
flutter build web --release --dart-define="API_BASE_URL=${API_URL}"
