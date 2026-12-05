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


## Classroom showcase v0.4.0 — ২৩ নভেম্বর ২০২৬

Added third additive migration 202611230002_showcase_features.sql to the dedicated Modern Digital Library project only. Existing users/books/files preserved. Local SQL/handler tests: 14 passed; Flutter analyzer: no issues; Flutter tests: 5 passed; actual widget preview render passed without emulator. A 360×800 layout and real offline bilingual model predictions are tested. Source training: 40 original examples, 10 simple held-out examples correctly classified; this is a small educational test, not a general accuracy claim.

Hosted showcase acceptance passed: two real Firebase-authenticated users, cross-user realtime rating update, idempotent retry/star change, own-only reading plans with relational book title, per-user summary, deployed standard GraphQL query and unauthorized denial, DB-sourced external video/audio URLs. First realtime attempt timed out; a fresh subscription rerun passed. Test retains a few educational ratings on an existing labelled sample book; synthetic Firebase accounts are deleted. Media URL HEAD reachability is not proof of native playback.

Actual bundled GSAP 3/Tailwind 4 Reading Studio loaded in a clean headless Chrome context at 390×844, received real authenticated summary values, refreshed, completed all card animations, had no page errors and stored no JWT in localStorage. Screenshot artifacts/reading-studio-preview.png. This is browser acceptance, not Android WebView acceptance. Native reading space/prediction screenshots come from actual Flutter widget rendering with a local Bengali font, not an emulator.

Gemini key entered directly by user into Supabase encrypted secrets; agent never saw its value. Gemini 2.5 is unavailable to new projects, and initial provider calls had 503/timeouts. Final current Interactions API revision 2026-05-20 with gemini-3.5-flash-lite returned a real Bengali answer; log live-ai.log. store=false, server-only key, verified Firebase JWT, DB quota 3/min and 20/day. Optional supported model fallback is gemini-3.1-flash-lite on 404/503. Do not promise provider availability; no fake fallback content.

Local pipeline scripts/check-and-build.sh completed backend tests → Vite build → Flutter analysis → Flutter tests → Android APK. GitHub Actions workflow source added, but no hosted GitHub run and no remote repository are claimed. Vite dependency security scan: 0 vulnerabilities after update to 6.4.6.

APK: artifacts/releases/Modern-Digital-Library-v0.4.0-Classroom.apk, versionName 0.4.0, versionCode 4, min API24, 203.2 MiB universal debug build. apksigner verified certificate SHA256 b6deb10f3bd10388ca0b9de125345f1a70c6849d42ade1867527f3bd2870b59e, matching prior builds. Known Firebase admin private key/key ID and Supabase secret/service-role credential scan passed. Generic PEM parser text in bundled crypto code is not a credential; complete PEM private-key payload scan also passed. SHA256 companion file saved. Earlier APKs preserved.

Remaining: SAP Crystal Reports integration (.rpt/Windows runtime) is not implemented; ordinary PDF share/export is clearly labelled separately. User has not answered whether teacher permits PDF instead. Android installation/update and real-device media, GPS, WebView and share-sheet checks remain user acceptance; no emulator was launched.


## 2026-11-25 — Bengali library learning media

Created three original Bengali narrated slide videos and three original Bengali audio lessons/story. Narration generated locally with Piya Bengali synthetic voice and labelled as synthetic in credits. No copied commercial media. H.264 baseline/yuv420p + AAC MP4 and MP3; video durations 53–56 seconds, audio 36–42 seconds. All six files decoded locally without error and had non-silent audio peaks; review frames inspected for Bengali text/layout. Evidence: artifacts/test-results/library-media-local.json.

Public bucket library-learning-media holds only original, non-sensitive learning content. Private library-files/library-images buckets and their policies unchanged. Privileged upload uses server credentials from ignored local files, passed only on curl stdin. Prior media rows backed up in .local/media-before-20261125.json. Idempotent 202611250001_library_learning_media.sql replaces exactly the two known seeded URLs while preserving those row IDs and any user-added media; adds four further entries. Migration passed local SQL tests before hosted apply. Total 15 backend tests pass including idempotence, verified-read and client-write denial.

Hosted acceptance used a temporary verified Firebase account to fetch the real library_media table, then clean headless Chrome loaded all six cloud media URLs. Each passed metadata/duration, play, pause and seek; video frames decoded. Unrelated Butterfly/SoundHelix entries no longer present. Synthetic Firebase test account removed. Evidence: library-media-cloud.json and library-media-playback.log. Android ExoPlayer real-phone playback remains user acceptance; no emulator launched. No Flutter code changed and no APK rebuild needed for this database-driven content update.


## 2026-12-01 — Catalog cover images and overflow repair, v0.4.1+5

CatalogCard now loads uploaded private cover images using signed URLs; books without covers or failed signing/image downloads fall back to original category-specific vector artwork. Card uses an adaptive Row/Column and wrapped metadata rather than height-constrained ListTile leading content. Legacy BookCover scales within short constraints. No book/user data changed.

15 backend tests and 10 Flutter tests passed; analysis no issues. New regression tests cover 320px width and 1x/1.5x/2x text scaling, long title/author, tap navigation, signing failure and compact BookCover overflow. Actual Flutter preview rendered and visually inspected at artifacts/catalog-covers-preview.png (illustrative sample rows, not a live database screenshot). Local check/build pipeline passed.

APK artifacts/releases/Modern-Digital-Library-v0.4.1-Covers.apk built with versionCode 5, min API24. Signature verified and matches v0.4.0 certificate SHA256 b6deb10f3bd10388ca0b9de125345f1a70c6849d42ade1867527f3bd2870b59e. Server-credential and complete PEM payload scan passed. SHA256 file saved; old APK retained. Phone installation/real uploaded-cover display acceptance remains user verification.


## 2026-12-01 — v0.4.2 visual refinement

Shared theme/ReadingHero and FeatureHub card layout refreshed. Wide normal-text screens use two columns; small width or text scaling above 1.3 uses a single column. Catalog gains a clear search heading and consistent themed fields. Actual Flutter widget previews at artifacts/reading-space-preview.png and prediction-preview.png rendered and inspected; these are renderer previews, not phone screenshots.

Existing 15 backend and 10 Flutter tests passed via interface-refresh-pipeline.log, analyzer no issues. Additional interface_layout_test.dart passed 2 tests at 320×800, 1.5x/2x text scaling, verifying no overflow and access to the final AI feature card. APK versionName0.4.2/versionCode6/minAPI24 built; signature matches prior classroom updates. Known admin/server credential and complete PEM payload scans passed. Delivery APK and SHA256 beside prior releases. No database migration or user data change. Real phone installation check remains user acceptance.


## 2026-12-01 — Extra book categories

v0.4.3+7 adds Islamic, Grammar, Health, Education consistently to filter/upload UI, DB CHECK and library_publish_book validation. Existing data/permissions unchanged. New isolated SQL fixture test claims a username, publishes and filters each added category, rejects unknown category. 16 backend + 12 Flutter tests passed; analyzer no issues and Android build passed (new-categories-pipeline.log). Category artwork preview rendered/inspected; sample titles in preview are illustrative, not uploaded books. Hosted migration applied and category CHECK read-back confirms all nine values. APK signature matches prior versions and admin/server credential/PEM scan passed. Final APK and SHA256 saved under artifacts/releases/Modern-Digital-Library-v0.4.3-Categories.apk. Real-phone update remains user acceptance.


## 2026-12-05 — Upload prerequisite fix

Hosted read-only check confirmed Islamic/new category rules enabled. Last-day aggregate showed 3 book objects and 3 cover objects with no associated username profile, explaining the publish guard after successful storage uploads. Preserved all uploaded objects and profile-required security. Client checks initialized access/profile before any upload, and reports explicit username, rate-limit, storage or connection guidance. Local pipeline:16 backend/12 Flutter tests passed; analyzer no issues; APK0.4.4+8 built and signature verified matching prior release. Credential/PEM scan passed. Real user's retry after choosing a username remains pending; no direct real-book write performed by agent.
