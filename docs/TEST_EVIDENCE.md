# Test evidence — 2026-11-09 (Asia/Dhaka)

## Backend build/unit

Command: `npm --prefix backend/functions test`
Result: TypeScript build passed; 3 tests passed, 0 failed.
Evidence: `artifacts/test-results/backend-unit.log`.

Coverage: normalized/restricted usernames, all 9 reaction transitions, desired-state retry idempotency, invalid identifiers and corrupted-counter rejection.

## Local integration / database security

Command from project root:
```sh
./backend/functions/node_modules/.bin/firebase emulators:exec --project demo-modern-library --only auth,firestore 'npm --prefix backend/functions run test:integration'
```
Result: 7 tests passed, 0 failed; emulator process exit 0.
Evidence: `artifacts/test-results/backend-emulator.log`.

- Concurrent normalized username claim has one winner; rename denied.
- Concurrent reactions, repeated desired state, switch and removal keep totals correct.
- Per-account request quota rejects excess requests.
- Private user document owner-only; anonymous/unverified/disabled/revoked sessions denied.
- Client cannot mutate identity mapping, profiles, roles, counts or raw reactions.
- Catalog query must constrain status to published; draft reads rejected.
- Auth emulator issues session JWT; handlers reject malformed token/unverified email/unlinked phone, accept linked account reaction, reject session after logout-all cutoff.

Auth tests call callable handlers directly with Auth emulator tokens; they do not test production Google JWT signatures, HTTP callable middleware, live App Check or real SMS delivery. Test phone identity is set by Admin SDK only inside the emulator, so this is not an OTP delivery test. Local emulator App Check enforcement is disabled via Firebase CLI's FUNCTIONS_EMULATOR flag; production defaults to enabled.

## Dependencies

Production audit result: 0 known vulnerabilities at this scan. Development-inclusive audit: 13 moderate, 0 high/critical; Firebase CLI transitive packages need further review. No force downgrade/major override applied to those tools. Same-major gRPC override resolves the known high advisories and emulator tests pass. JSON reports in `artifacts/test-results/`. A clean audit is not a security certification.

Local tests ran on Node 24.21.0 / Java 21.0.7, arm64 macOS. Cloud Functions runtime is configured Node 22; target-runtime validation remains required. Current rules test tools require Node >=24.12 for local development.

## Flutter checks

Flutter 3.47.9 / Dart 3.13.7, Android-only scaffold. Dependency resolution succeeded and pubspec.lock is saved.

- `flutter --no-version-check analyze --no-pub`: passed, no issues.
- `flutter --no-version-check test --no-pub`: 1 widget test passed. Missing cloud configuration does not expose login controls or initialize an unconfigured backend.
- Dart/assets debug bundle build passed (exit 0): `flutter --no-version-check build bundle --debug --no-pub --target-platform=android-arm64`; app/build/flutter_assets/kernel_blob.bin generated. This is not an APK or native Android build.
- Evidence: artifacts/test-results/flutter-analyze.log, flutter-test.log and flutter-bundle-build.log (bundle command succeeds silently).
- AndroidManifest has INTERNET permission, OS backup disabled, cleartext HTTP only in debug for emulators. Template debug-key release signing removed; production release signing remains pending.

## Not verified yet

Android APK build/install, actual Firebase project deployment, live email/Google/SMS, Play Integrity, push notification delivery, reader, uploads, comments and private cache cleanup.

Storage denies all requests intentionally until upload quarantine validation exists. No online database/bucket has been configured.

## Supabase foundation — 2026-11-09

8 local tests passed (5 PGlite/PostgreSQL tests and 3 dependency-mocked bootstrap tests). Tests use simulated Supabase auth helper/roles, not a hosted database or concurrent multi-connection environment. Deno strict check and lockfile generated for Edge function; deployment/runtime credentials/App Check not tested. Logs: postgres-foundation.log and edge-typecheck.log.

Legacy Firebase tests re-run after removing phone gate: 3 unit + 7 emulator tests passed (backend-no-phone.log). Flutter analysis 0 issues, 1 setup widget passed, Dart/assets build with public config passed (flutter-supabase-*.log). Native APK build result separate, not yet signed off.

Public Supabase auth settings probe HTTP 200; no privileged credential supplied and no cloud data/schema written. Endpoint root OpenAPI probe required a secret key and was not used for connectivity sign-off.


## Hosted acceptance ২৩ নভেম্বর ২০২৬

Target: Modern Digital Library only, wifoldjrgtltiibdsasr. Both additive migrations applied. enroll-account Edge Function deployed and server secret installed securely. SQL/handler local tests: 10 passed. Flutter analyzer: no issues. Existing Flutter test: passed.

Actual Firebase JWT enrollment with unverified denial, authenticated REST, anonymous denial, concurrent unique username claims, PDF upload/private signed download, pagination/filter/search, cross-user WebSocket book-count and comment delivery, persisted replies passed. Separate PNG upload and second-user signed image download passed. Logs: artifacts/test-results/cloud-acceptance-20261123.log and cloud-image-20261123.log.

Synthetic example.invalid accounts were verified via Admin SDK and removed after testing; this does not verify real email delivery. Eight original labelled sample books remain for presentation. End-user Android installation and email-link delivery remain to be tested by the user. APK build/signature evidence will be appended after successful build. No phone OTP requirement.

Final delivery: Android debug APK v0.2.0+2 built successfully, apksigner verified, API 24 minimum, all three Android ABIs. APK credential scan passed. Delivery: artifacts/releases/Modern-Digital-Library-v0.2.0.apk. SHA256 saved beside APK. Mobile install and real email delivery require user validation. ERD visual: artifacts/library-erd.svg.


## Email OTP delivery completed ২৩ নভেম্বর ২০২৬ evening

User configured Gmail custom SMTP directly in Supabase using a Google App Password; no SMTP password was shared with agent or stored in source/APK. After SMTP save, config push succeeded: six-digit codes, 600-second expiry, 60-second resend, confirmation and magic-link templates contain .Token and no verification URL. One requested OTP email to the user received HTTP 200; user confirmed the OTP email arrived in Gmail.

New email-otp-session Edge Function deployed. Real hosted fixture tests passed: absent/invalid/forged sessions denied, wrong and already-used codes denied, existing Firebase UID preserved, new verified Firebase account created, disabled Firebase account refused. Fixture accounts deleted in Firebase and Supabase. This test uses admin-generated fixture codes and does not itself send emails; separate real inbox delivery above confirmed by user. Evidence: artifacts/test-results/live-email-otp-acceptance.log and email-otp-delivery-request.json.

Flutter uses a separate in-memory OTP Auth client with AuthFlowType.implicit for direct numeric OTP (no PKCE redirect/storage), then exchanges the verified session for Firebase signInWithCustomToken. Main library client, data security and prior Firebase identities unchanged. Native sessions remain logged in after APK update; logout is needed to inspect the new OTP entry screen. Previous password/link methods preserved in legacy backend but no longer shown in the new login UI.

Local checks: 13 backend/security tests and 3 Flutter tests passed; analyzer no issues. Final APK v0.3.0+3 built; Android signature matches existing APK, minimum API 24. Firebase service key and Supabase server-key bundle scans passed. Delivery file: artifacts/releases/Modern-Digital-Library-v0.3.0-Email-OTP.apk, SHA256 beside it. Existing v0.2.0 APK preserved. User must still install this update and enter an OTP on Android to complete native-device acceptance. No emulator requested.
