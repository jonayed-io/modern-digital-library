# বর্তমান Classroom কাজ — ২৩ নভেম্বর ২০২৬

সর্বশেষ তালিকা: [Teacher demo checklist](docs/TEACHER_DEMO.bn.md)। নিচের পুরোনো পরিকল্পনার unchecked অংশগুলো বৃহত্তর ভবিষ্যৎ পরিকল্পনার রেকর্ড; বর্তমান অ্যাপের সব ফিচার অনুপস্থিত বোঝায় না।

- [x] ইমেইল OTP, Firebase JWT ও UID বজায় রেখে login
- [x] Cloud বই, upload, pagination, username, live comment/reaction
- [x] Rating, reading plan/datepicker, report, media, map, offline ML interface
- [x] GSAP/Tailwind Reading Studio এবং বাস্তব GraphQL server
- [x] স্থানীয় check/build pipeline এবং GitHub Actions workflow source
- [x] Real Gemini 3.5 Flash-Lite বাংলা উত্তর hosted acceptance পাস
- [ ] SAP Crystal Reports-এর বাধ্যতামূলকতা সম্পর্কে ব্যবহারকারীর উত্তর
- [ ] নতুন APK ফোনে install করে GPS/media/WebView/share যাচাই

## আগের পরিকল্পনা ও ইতিহাস

# Tasks

## পরিকল্পনা
- [x] মূল requirement ও existing folder পরীক্ষা
- [x] technology comparison ও official references
- [x] নতুন আটটি feature-এর design ও acceptance criteria
- [x] scope, privacy, roadmap ও progress policy
- [x] ব্যবহারকারীর মূল development approval — ৯ নভেম্বর ২০২৬
- [ ] প্রকৃত submission deadline নিশ্চিত করা

## বাস্তবায়ন — সবগুলো বাকি
- [ ] toolchain audit/install ও clean Android build
- [ ] dependency/reader compatibility ও license prototype
- [ ] Firebase dev project, billing/quotas, App Check, region, configuration
- [ ] Auth, Google linking, JWT/session, password reset ও logout cleanup
- [ ] email verification (Phone verification ব্যবহারকারীর নির্দেশে বাদ)
- [ ] username concurrent claim ও availability
- [ ] database/storage rules, indexes ও negative security tests
- [ ] secure upload validation ও catalog/admin
- [ ] PDF/EPUB reader, offline, progress, notes/bookmarks
- [ ] personal library ও simple statistics
- [ ] comments/replies, ratings/reviews ও moderation
- [ ] reaction transaction ও live counts
- [ ] private notification inbox, outbox ও real Android FCM
- [ ] admin progress dashboard with verified evidence
- [ ] backup/restore, privacy/account deletion workflow
- [ ] real-device integration, release APK build/install, demo/documentation

## পরে বা সময় সাপেক্ষে
- [ ] advanced highlights ও detailed goals/streaks
- [ ] public reading lists
- [ ] AI recommendations/summary
- [ ] voice search, TTS, full multilingual interface

## বর্তমান foundation — আলাদা যাচাই
- [x] Java 21, Node 24 এবং disk/tool availability audit
- [x] আগের পরিকল্পনার backup; source backup helper ও ZIP integrity check
- [x] Backend TypeScript build ও ৩টি domain test
- [x] username claim/availability transaction ও emulator concurrency test
- [x] reaction desired-state transaction ও emulator count/retry test
- [x] private access, disabled account ও session cutoff rules-এর negative tests
- [x] Auth emulator-এ handler JWT/verification/logout tests
- [x] production npm audit: 0 known vulnerability (বর্তমান scan)
- [ ] development tools-এর 13 moderate audit findings পর্যালোচনা/সমাধান
- [x] Flutter 3.47.9/Dart 3.13.7 চালু, dependency resolve, analyze (0 issue), widget test (1 pass)
- [ ] Android SDK setup ও APK baseline build
- [ ] অ্যাপ থেকে real Firebase/Android end-to-end verification

Foundation-এর checkmark কোনো পূর্ণ user-facing feature complete হওয়ার ঘোষণা নয়।

- [x] Downloaded Firebase Android client JSON project/package যাচাই ও Flutter build defines তৈরি
- [ ] Firebase Auth providers enable ও live authentication পরীক্ষা

- [x] Email/Password provider Enabled screenshot দিয়ে নিশ্চিত
- [x] Debug certificate তৈরি ও SHA fingerprints keytool দিয়ে যাচাই
- [ ] Firebase Android settings-এ SHA-1/SHA-256 যুক্ত ও refreshed client JSON সংগ্রহ
- [ ] Gradle signing report/APK signing verification

- [x] Updated Firebase JSON: project/package, SHA-1 OAuth client ও web client যাচাই; backup রেখে update
- [ ] Google sign-in app code, native integration ও real-device test
- [x] Phone verification requirement বাদ — ব্যবহারকারীর স্পষ্ট নির্দেশ; no SMS implementation needed

## No-card adaptation
- [x] Official free-backend/storage/auth/SMS constraints researched
- [x] Firestore asia-south1 initial deny-all setup screenshot confirmed
- [ ] Supabase Free account/project availability verify
- [ ] Firebase third-party Auth/server claim integration prototype and tests
- [ ] PostgreSQL schema/RLS/transaction migration and new tests
- [ ] Private storage/quarantine/realtime/functions adapter implementation
- [x] Real SMS requirement waived by user — phone verification বাদ

## Supabase foundation
- [x] Free Mumbai project ও Firebase integration Enabled screenshot verified
- [x] Public key connectivity check (HTTP 200)
- [x] Firebase JWT client adapter + SQL migration + role bootstrap source
- [x] 8 PostgreSQL/bootstrap local tests; Deno type check; Flutter analysis/test/bundle
- [ ] SQL/Edge cloud deployment + secure server secrets/App Check
- [ ] Hosted RLS/concurrency/realtime/complete session revocation tests
