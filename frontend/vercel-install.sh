#!/usr/bin/env bash
set -euo pipefail

if [ ! -d ".flutter-sdk" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable .flutter-sdk
fi

export PATH="$PWD/.flutter-sdk/bin:$PATH"
flutter config --no-analytics
flutter --version
