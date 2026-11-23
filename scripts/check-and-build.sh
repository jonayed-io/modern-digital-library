#!/usr/bin/env bash
# Fail closed: no APK is copied to releases unless all checks and build pass.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root/backend/sql-tests"
npm test
cd "$root/web-demo"
npm run build
cd "$root/app"
flutter_bin="${FLUTTER_BIN:-$root/.tools/flutter/bin/flutter}"
"$flutter_bin" analyze --no-pub
"$flutter_bin" test --no-pub
"$flutter_bin" build apk --debug --dart-define-from-file=config/firebase.android.json
