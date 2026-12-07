# Project Progress

শেষ আপডেট: ৯ নভেম্বর ২০২৬ (Asia/Dhaka)।

## বর্তমান পরিধি ও প্রযুক্তি

ব্যবহারকারী Phone verification বাদ দিয়েছেন। Email verification এবং Google Login থাকবে। কার্ড নেই; paid Firebase upgrade নয়। Flutter + Firebase Auth + Supabase Free data/storage/functions selected path। পুরোনো Firebase backend ও project সংরক্ষিত, deployed নয়।

## Account setup নিশ্চিত

- Firebase modern-digital-library, Android package dev.modernlibrary.modern_digital_library।
- Email/Password ও Google Enabled screenshots-এ নিশ্চিত; refreshed client JSON ও matching SHA-1 OAuth client যাচাই। SHA-256 যোগ ব্যবহারকারী জানিয়েছেন।
- Firestore (default), asia-south1, initial deny-all rules screenshot-এ নিশ্চিত; Storage billing না থাকায় চালু নয়।
- Phone provider Enabled/SMS BD-only আগে setup হয়েছিল; এখন requirement বাদ, SMS ব্যবহার হবে না।
- Supabase wifoldjrgtltiibdsasr, Free, Mumbai, Healthy screenshot-এ নিশ্চিত। Existing libroai project অক্ষত থাকবে।
- Supabase Firebase Third-Party Auth modern-digital-library Enabled screenshot-এ নিশ্চিত।

## বর্তমান code ও যাচাই

- Supabase public config saved; Firebase JWT callback, role-bootstrap client and PostgreSQL RPC adapter added।
- SQL migration contains verified identity/session gates, grants/RLS, username, reaction and notes foundation। NOT applied to cloud।
- bootstrap-account Edge Function verifies Firebase JWT/revocation + App Check, grants authenticated role; server secret not installed, function not deployed।
- Phone restriction removed from legacy backend; no-phone reaction regression tests pass।
- PostgreSQL/PGlite 5 tests + mocked bootstrap handler 3 tests pass। No hosted/concurrent PostgreSQL/Reatime sign-off।
- Legacy backend build + 3 unit + 7 Auth/Firestore emulator tests pass।
- Flutter analysis 0 issues, 1 setup screen test, config-based Dart/assets bundle build passed।
- Deno strict type check + locked dependencies passed।
- Public Supabase auth settings read-only probe HTTP 200; no schema/data written to cloud।
- Android SDK platform 36/build-tools/platform-tools installed。 Native debug APK build passed; app/build/app/outputs/flutter-apk/app-debug.apk exists (88 MB). apksigner verification passed; SHA-1/SHA-256 match Firebase-configured debug certificate. Emulator/system image installation started for actual interface preview; no emulator/device was installed/connected at quick audit.

Feature acceptance remains 0% fully verified end-to-end; local foundation tests are not completed app features. Current security limitations/deployment steps: docs/SUPABASE_SETUP.bn.md.

## পরবর্তী কাজ

1. Running native APK build result inspect/fix; verify actual APK signing if successful।
2. Obtain/store Firebase server credential securely, configure App Check; never ask secret in chat।
3. Deploy SQL and bootstrap function to wifoldjrgtltiibdsasr via authenticated CLI/dashboard and verify live auth/RLS।
4. Complete Google app login, secure upload, comments/replies/reactions realtime, notifications and reader/admin।
5. Cross-provider logout/revocation and already-open Realtime/Storage access tests required।

Every session: inspect these files/code first. No important delete/replace without permission; source backups in backups/ exclude private signing keys and secrets. Deadline still needs confirmation.

Firebase server credential downloaded by user, project/type checked and saved owner-only in ignored .local/secrets; secret env file prepared for Supabase server secret storage. No credential contents printed, committed, bundled or uploaded yet.

## Quick status requested by user

Existing interfaces only: login/registration, email verification, username/account, setup error; password reset is an action on the login form, not a separate screen. No Home/catalog/reader/community/admin UI yet. Rough overall implementation/preparation estimate 10–15%, remaining 85–90%; full end-to-end feature acceptance still 0%. This estimate is not test-derived weighted completion. Last cloud task: Supabase CLI browser login waiting for verification code (session 89881); schema/Edge deployment still pending. Emulator install session 61932; inspect before starting duplicate setup.

## Session handoff — ৯ নভেম্বর ২০২৬; ব্যবহারকারী কাল চালাবেন

- User explicitly stopped for today; resume only when they return. Preserve current files; no fresh project setup.
- Android Emulator installed and booted: project-local AVD ModernLibraryPreview, Android 30 ARM64 AOSP; debug APK installed and launched successfully. Previous install/build-pending notes above are superseded.
- Actual login and registration previews: artifacts/previews/02-login.png and 03-registration.png. Initial keyboard-visible preview: 01-current-app.png.
- Account/email-verification preview NOT verified: adb text entry truncated synthetic email, sign-in returned invalid-email. artifacts/previews/04-email-verification.png actually shows this login error; filename is misleading and must not be presented as verified email screen.
- Synthetic fixture created using scripts/preview-account.cjs; credentials only in .local/preview-account.json. Fixture subsequently marked verified for preview. On resume inspect fixture state, use reliable full text entry if needed, then clean up ONLY this marked synthetic account using helper. Never print credentials or delete real users.
- Latest user report: roughly 10–15% implementation/preparation, 85–90% remaining; APK and 19 local tests passed; no complete hosted end-to-end acceptance.
- Exact next development task: finish Supabase CLI authentication, then apply prepared SQL migration and deploy bootstrap-account Edge Function/server secret to ONLY wifoldjrgtltiibdsasr. Previous CLI login may expire overnight; inspect before restarting login. Do not touch libroai project.
- Firebase server credential already stored privately in .local/secrets; do not ask user to generate it again. No cloud SQL/Edge deployment completed yet. App Check configuration/live authorization tests remain.
- Preview automation was slow and emulator graphics logged ColorBuffer errors. Inspect current emulator/process state before launching duplicates. Phone verification remains excluded; no paid upgrade.


## ২৩ নভেম্বর ২০২৬ classroom feature delivery update

User resumed and requested Android phone APK, no laptop emulator. Phone verification explicitly excluded again. Supabase CLI authenticated; dedicated project restored by user, other libroai untouched. Both SQL migrations applied to hosted project wifoldjrgtltiibdsasr. Private library-files (10 MB PDF/EPUB) and library-images (5 MB JPEG/PNG/WebP) buckets and owner-prefix upload/read policies created. PostgreSQL publication enabled for library_books and library_comments.

New Flutter LibraryScreen, BookScreen, UploadBookScreen added without removing AccountScreen. Search, category dropdowns, server pagination (six books/page), PDF/EPUB/cover picker/upload, signed download, comment/reply and live reaction count integrated. ERD: docs/library-erd.mmd. REST endpoint: POST /rest/v1/rpc/library_list_books using Firebase ID token and public API key.

JWT enrollment endpoint enroll-account deployed; Firebase server credential installed only as Supabase server secret. Direct APK enrollment verifies Firebase signature/project/expiry/revocation plus fresh verified/not-disabled user, grants only authenticated role. It does not require Play Integrity. Original stricter bootstrap-account handler/code preserved; not deployed in this session. Database RLS and session cutoff remain enforced.

Real hosted acceptance script scripts/live-acceptance.cjs passed anonymous denial, unverified enrollment denial, real Firebase JWT enrollment, concurrent username claim uniqueness, private PDF upload/publication/signed download, search/category/pagination, cross-user WebSocket live like count, comments and reply. Evidence artifacts/test-results/cloud-acceptance-20261123.log. Seven original labelled sample PDFs retained; synthetic Firebase accounts removed. Fixture verification was server-set solely for testing, not a real email-delivery acceptance. Cover/image picker path is implemented; separate image transfer test pending.

Local tests: 10 SQL/handler tests pass; Flutter analyze no issues and existing Flutter test passed. New Android build running; do not hand out the Nov 9 APK as new. Version now 0.2.0+2. Build log artifacts/test-results/android-build-20261123.log. Initial build was stopped after stalled dependency network reads, then restarted with IPv4 and bounded Gradle HTTP timeouts. No emulator tests this session per user preference.

Image acceptance completed too: real PNG uploaded, attached as published cover, signed image downloaded byte-for-byte by a second authenticated user. Evidence artifacts/test-results/cloud-image-20261123.log. Eight labelled demo books now retained. Both test runs removed their synthetic Firebase accounts. User expressly requested direct Android phone installation; no emulator work should be resumed for this delivery.

Final delivery: Android debug APK v0.2.0+2 built successfully, apksigner verified, API 24 minimum, all three Android ABIs. APK credential scan passed. Delivery: artifacts/releases/Modern-Digital-Library-v0.2.0.apk. SHA256 saved beside APK. Mobile install and real email delivery require user validation. ERD visual: artifacts/library-erd.svg.


## Email OTP change in progress ২৩ নভেম্বর ২০২৬ evening

User requested email OTP passwordless entry instead of verification links. Existing Firebase UIDs, books and library database remain unchanged. Source backup made before edits. Added independent memory-only Supabase OTP client, new EmailOtpForm, server email-otp-session bridge and tests. New account UI no longer sends Firebase verification links or asks for a password; already logged-in sessions remain logged in until logout. Legacy backend methods and prior APK remain preserved.

Supabase consumes the code; bridge verifies only this project's signed Auth session using Auth user API, requires confirmed nonanonymous email, looks up Firebase user by trusted email, preserves existing UID, refuses disabled accounts, marks email verified and returns a custom Firebase token. New endpoint deployed. Library still uses Firebase JWT/RLS. 13 SQL/handler tests and 3 Flutter tests passed; analyzer no issues. v0.3.0+3 APK built and signature verified, but not yet delivered.

SMTP setup awaiting user: Gmail App Password created by user; never sent to chat/agent. User entering Gmail sender/name/host smtp.gmail.com/465/username/app-password directly into Supabase dashboard. Latest instruction: paste Google App Password (not regular password), remove spaces, Save changes. Do not read or log SMTP password.

Config declares six-digit OTP, 600-second expiry, 60-second resend and numeric-only confirmation/magic-link HTML at supabase/templates/email-otp.html. First config push rejected because custom SMTP was not yet saved; no claim OTP template is active. After SMTP saved, rerun supabase config push --remote=wifoldjrgtltiibdsasr --yes --agent no, verify only intended Auth changes, then scripts/test-live-email-otp.cjs. Live acceptance script uses only synthetic example.invalid accounts with admin-generated OTP (no real email sends), checks wrong/replay codes, old UID preservation, new creation and disabled-account denial, cleans up fixtures. Private Supabase server test key prepared in ignored .local/secrets/supabase-otp-test-keys.json, never bundle or print. Real inbox delivery must still be confirmed by user.


## Email OTP delivery completed ২৩ নভেম্বর ২০২৬ evening

User configured Gmail custom SMTP directly in Supabase using a Google App Password; no SMTP password was shared with agent or stored in source/APK. After SMTP save, config push succeeded: six-digit codes, 600-second expiry, 60-second resend, confirmation and magic-link templates contain .Token and no verification URL. One requested OTP email to the user received HTTP 200; user confirmed the OTP email arrived in Gmail.

New email-otp-session Edge Function deployed. Real hosted fixture tests passed: absent/invalid/forged sessions denied, wrong and already-used codes denied, existing Firebase UID preserved, new verified Firebase account created, disabled Firebase account refused. Fixture accounts deleted in Firebase and Supabase. This test uses admin-generated fixture codes and does not itself send emails; separate real inbox delivery above confirmed by user. Evidence: artifacts/test-results/live-email-otp-acceptance.log and email-otp-delivery-request.json.

Flutter uses a separate in-memory OTP Auth client with AuthFlowType.implicit for direct numeric OTP (no PKCE redirect/storage), then exchanges the verified session for Firebase signInWithCustomToken. Main library client, data security and prior Firebase identities unchanged. Native sessions remain logged in after APK update; logout is needed to inspect the new OTP entry screen. Previous password/link methods preserved in legacy backend but no longer shown in the new login UI.

Local checks: 13 backend/security tests and 3 Flutter tests passed; analyzer no issues. Final APK v0.3.0+3 built; Android signature matches existing APK, minimum API 24. Firebase service key and Supabase server-key bundle scans passed. Delivery file: artifacts/releases/Modern-Digital-Library-v0.3.0-Email-OTP.apk, SHA256 beside it. Existing v0.2.0 APK preserved. User must still install this update and enter an OTP on Android to complete native-device acceptance. No emulator requested.


## ২৩ নভেম্বর ২০২৬ রাত — Classroom v0.4.0

Resume point: all currently requested classroom features implemented and checked except literal SAP Crystal Reports, which needs teacher clarification/Windows runtime. Numeric email OTP remains; no phone OTP. APK v0.4.0 built and verified with previous signing certificate. Native update acceptance pending on user's own phone. Detailed 22-item mapping: docs/TEACHER_DEMO.bn.md; evidence: docs/TEST_EVIDENCE.md. Real AI/GraphQL/GSAP Studio/rating/plans tests passed, local build pipeline passed. No GitHub-hosted CI run claimed. Existing code/APKs preserved; backup helper creates source-only ZIP.

Next action: install artifacts/releases/Modern-Digital-Library-v0.4.0-Classroom.apk over old version; open catalog → top Reading Space icon; test media/map/Studio/report share. Resolve whether PDF is accepted instead of Crystal Reports. Do not replace project or restart development.


## ২৫ নভেম্বর ২০২৬ — লাইব্রেরির নিজস্ব বাংলা মিডিয়া

User requested all media setup. Created and uploaded 3 Bengali narrated slide videos + 3 Bengali audio lessons/story; replaced unrelated seeded media through idempotent migration and preserved existing user data. v0.4.0 reads new rows without APK update. Local decode and browser cloud play/pause/seek for all six passed; 15 backend tests pass. Next user action: leave/reopen শেখার মিডিয়া on phone, play reading-habit video and window-seat story audio. Source assets/transcripts: output/media; scripts/media contains reproducible creation/upload/check tools. Native phone acceptance still needed.


## ১ ডিসেম্বর ২০২৬ — ছবিসহ catalog v0.4.1

User screenshot showed generic book icons and Bottom overflow by 2 pixels. Catalog now uses a flexible custom card with 76×108 cover area. Existing private uploaded cover_path resolves through signed library-images URL; absent/failed cover uses original category-specific vector illustration, not a claimed publisher cover. Long title/author and larger text wrap without fixed ListTile height. Legacy compact BookCover scales to fit constrained height. No cloud book data changed. v0.4.1+5 update uses existing signing key. Backend 15 tests and Flutter 10 tests passed, analyzer no issues. New tests cover 320px screen at 1x/1.5x/2x text, navigation, cover-signing failure and old compact-cover overflow.


## ১ ডিসেম্বর — Interface refresh v0.4.2+6

Refined shared green/gold Material theme, original stacked-books vector hero illustration, decorative restrained shapes, consistent borders/chips/buttons and clear catalog search heading. Reading Space uses responsive two-column feature cards, falling back to one column for narrow viewports or large text. Existing routes, JWT/login, uploaded covers and database data preserved. Rendered actual FeatureHub/Prediction previews inspected. Backend 15 + Flutter suite 10 + two additional 320px/1.5x/2x Reading Space accessibility tests passed; analyzer no issues. Local pipeline built APK; existing certificate and server-credential scan verified. Delivery: artifacts/releases/Modern-Digital-Library-v0.4.2-Design.apk. User phone update acceptance pending.


## ১ ডিসেম্বর — চারটি নতুন category, v0.4.3+7

Added Islamic, Grammar, Health and Education to catalog filter/upload selectors and original fallback cover artwork. Existing five categories retained, total nine. Additive migration 202612010001_extra_book_categories.sql widens the category CHECK and replaces publish validation with the same nine-category allowlist; original authorization/username/storage ownership/rate limit checks preserved. Local 16 backend and 12 Flutter tests passed, analyzer no issues, pipeline APK built. New SQL test publishes/filters every new category with an isolated initialized/claimed fixture user and denies unknown category. Migration applied only to Modern Digital Library, hosted CHECK read-back confirmed. Signature and credential scan passed. APK artifacts/releases/Modern-Digital-Library-v0.4.3-Categories.apk; existing phone update acceptance pending. ML remains its existing five-class educational model; no retraining claimed.


## ৫ ডিসেম্বর — Upload failure / username prerequisite, v0.4.4+8

User screenshot showed generic upload error for Islamic book with PDF/cover selected. Hosted category CHECK confirmed all nine values enabled. Read-only aggregate of last-day storage objects found 3 PDFs and 3 covers, all belonging to UIDs without library_profiles rows. This matches publication function's existing 'Choose a username first' guard: files were uploaded before prerequisite was checked. No user files/data deleted. User instructed to save username on account screen before retry. Upload.save now initializes authenticated access and checks profile/username before uploading either file; missing profile gets explicit Bengali guidance. Postgrest rate/username and storage failures have differentiated messages. Security guard preserved. New APK pending build acceptance below.

Upload fix delivery: local pipeline passed 16 backend +12 Flutter tests, analyzer no issues, Android build succeeded. APK artifacts/releases/Modern-Digital-Library-v0.4.4-Upload-Fix.apk signature matches previous certificate, admin/server credentials and complete PEM payload scan passed. SHA256 saved alongside; old APK preserved. User must save own username and retry real upload; no claim of real-file publication success yet.


## ৫ ডিসেম্বর — Academic report delivered

Prepared 30-page easy-English report for Modern Digital Library. Cover follows supplied reference (University of Chittagong/DCSE, teacher Samia Muntaha, 5th Semester, session2022-23, submissionDecember6,2026), with Mohammad Jonayed and studentID23701054. Interior uses distinct green/gold academic layout. Includes declaration, acknowledgement, abstract, contents, list of figures, architecture/authentication diagrams, implementation-level ERD, labelled actual Flutter/browser previews, media frame, feature explanations, API/security/testing/build chapters and references. No separate unfinished-work section at user's request; no false Crystal/TFLite/hosted-CI claims. All30pages rendered/reviewed; final cover and ERD rechecked. Output: output/pdf/report/Modern-Digital-Library-Project-Report-Mohammad-Jonayed-23701054.pdf (about1.17MB). Source generator tmp/report/build_report.py. No application/backend changes in report task.


## December 6, 2026 - Final academic report revision
Added six student-supplied Android screenshots (categories, book details, plans, report, map and AI). Replaced the crowded ERD with two landscape diagrams that distinguish SQL book foreign keys from logical UID/path references. Preserved the academic cover. Final report: output/pdf/report/Modern-Digital-Library-Final-Report-Mohammad-Jonayed-23701054.pdf (33 pages). All pages rendered and visually reviewed; cover identifiers and figure count checked. No application or database changes.
