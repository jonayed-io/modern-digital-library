# Modern Digital Library

An Android digital-library application built with Flutter and Dart.

**Student:** Mohammad Jonayed  
**Student ID:** 23701054  
**Documented version:** 0.4.4 (build 8)

## Download and demonstrate the Android app

**[Download Android APK](https://github.com/jonayed-io/modern-digital-library/releases/download/v0.4.4/Modern-Digital-Library-v0.4.4-Upload-Fix.apk)** · **[Release details and checksum](https://github.com/jonayed-io/modern-digital-library/releases/tag/v0.4.4)** · **[Read the illustrated report](docs/submission/Project-Report.pdf)**

1. Open the APK download link on an **Android 7.0+ phone** (approximately 180 MB). iPhone and desktop browsers cannot install this Android APK.
2. Open the downloaded file and, if Android asks, allow installation from that browser/file manager for this installation. This is a debug-signed academic build, so it is not a Play Store download.
3. Open **Modern Digital Library**, enter an email you control, request the OTP and enter the code received in that inbox. Do not share the code.
4. Open the library to browse published books. Claim an available username before publishing your own permitted book file.
5. Open a book for comments, reactions, rating and a reading goal. Open Reading Space for media, maps, local prediction, Studio, reports, GraphQL and AI.

Cloud features need internet and an active backend. OTP delivery can take time; check spam and observe resend limits. AI availability depends on provider quota. Location requires device services and permission. The offline classifier runs on the phone. Private user data stays account-specific. An existing installation with the same signature can be updated without uninstalling.

### Suggested review route

**Screenshots below → final report → feature-to-code table → database migrations → commit history → Android download.** No GitHub account is needed to browse the public source. An app account/email OTP is needed for protected live features. This repository does not distribute server credentials or give dashboard access.

## Start here: project review

Welcome to the academic submission of **Modern Digital Library**. This repository contains the Flutter application, database migrations, backend functions, tests and development history.

| Review item | Open |
|---|---|
| Final illustrated academic report (33 pages) | [View / download report](docs/submission/Project-Report.pdf) |
| Main mobile application | [Flutter source](app/lib/) |
| Database tables, SQL functions and policies | [Database migrations](supabase/migrations/) |
| Server functions | [Backend source](supabase/functions/) |
| Recorded tests | [Test evidence](docs/TEST_EVIDENCE.md) |
| Commit history | [Development commits](https://github.com/jonayed-io/modern-digital-library/commits/main/) |

### Actual Android screenshots

Screenshots supplied by the student document the installed application. Counts and AI responses are snapshots, not fixed application data. The map screenshot shows the embedded university-area map; device GPS was unavailable in that capture.

<table>
<tr><th>Categories and books</th><th>Book details, rating and comment</th><th>Reading plans</th></tr>
<tr><td><img src="docs/submission/categories.jpg" width="230" alt="Category list and uploaded covers"></td><td><img src="docs/submission/detail.jpg" width="230" alt="Book details and reader interactions"></td><td><img src="docs/submission/plans.jpg" width="230" alt="Saved reading plans"></td></tr>
<tr><th>Reading report</th><th>Embedded Google Maps</th><th>Gemini AI assistant</th></tr>
<tr><td><img src="docs/submission/report.jpg" width="230" alt="Personal activity summary"></td><td><img src="docs/submission/map.jpg" width="230" alt="University of Chittagong map"></td><td><img src="docs/submission/ai.jpg" width="230" alt="Bengali AI reading conversation"></td></tr>
</table>

### Feature-to-code shortcuts

| Feature | Implementation | Data / backend |
|---|---|---|
| Email OTP and login | [OTP client](app/lib/core/email_otp.dart) | [OTP bridge](supabase/functions/email-otp-session/index.ts) |
| Unique username | [Account screen](app/lib/main.dart) | [Foundation SQL](supabase/migrations/202611090001_library_foundation.sql) |
| Catalog, forms, pagination and upload | [Library screens](app/lib/library_screen.dart) | [Database client](app/lib/core/supabase_data.dart) |
| Live comments and reactions | [Book UI](app/lib/library_screen.dart) | [Comments SQL](supabase/migrations/202611220001_library_demo_features.sql), [streams](app/lib/core/supabase_data.dart) |
| Rating, plans and datepicker | [RatingPanel / BookSchedule](app/lib/showcase_screen.dart) | [Rating and plan SQL](supabase/migrations/202611230002_showcase_features.sql) |
| Embedded media and Google Maps | [MediaPlayerScreen / LibraryMapScreen](app/lib/showcase_screen.dart) | [Media table](supabase/migrations/202611230002_showcase_features.sql) |
| Offline ML | [Dart classifier](app/lib/core/book_classifier.dart) | [Training script](scripts/train-book-classifier.py), [dataset](ml/book_category_dataset.json) |
| Tailwind and GSAP | [Studio JavaScript](web-demo/src/main.js), [CSS](web-demo/src/style.css) | [Summary SQL](supabase/migrations/202611230002_showcase_features.sql) |
| GraphQL | [Flutter screen](app/lib/showcase_screen.dart) | [GraphQL server](supabase/functions/library-graphql/index.ts) |
| REST / RPC and JWT | [API client](app/lib/core/supabase_data.dart) | [Server identity verification](supabase/functions/_shared/firebase-session.ts) |
| PDF summary | [ReportScreen](app/lib/showcase_screen.dart) | [Summary SQL](supabase/migrations/202611230002_showcase_features.sql) |
| Generative AI | [AssistantScreen](app/lib/showcase_screen.dart) | [Gemini backend](supabase/functions/reading-assistant/index.ts) |
| Build pipeline | [Build script](scripts/check-and-build.sh) | [Workflow configuration](.github/workflows/android.yml) |

**Viewing vs running:** browsing this public repository requires no login. The native Android application does not run inside the GitHub page. Running it requires an Android installation or a configured development environment. Live database rows, private book files and server secrets are not exposed by the repository.

## Features

- Email OTP login bridged to Firebase Authentication and JWT-protected APIs.
- Unique usernames, searchable nine-category catalog and pagination.
- PDF/EPUB uploads, private cloud files and cover images.
- Realtime comments, reactions and star-rating aggregates.
- Personal reading plans, datepicker and PDF reading-summary sharing.
- Original Bengali audio/video, embedded Google Maps and optional foreground GPS.
- Offline five-topic Naive Bayes classification.
- Reading Studio with Tailwind CSS and GSAP.
- REST/RPC, a GraphQL endpoint and a server-side Gemini assistant.

The PDF report feature uses Flutter PDF libraries, not SAP Crystal Reports. The on-device model is Naive Bayes, not TensorFlow Lite. GitHub Actions configuration is included; recorded build evidence is from the local pipeline.

## Code guide

| Area | Source |
|---|---|
| Application and account | `app/lib/main.dart` |
| Catalog, details, upload, comments | `app/lib/library_screen.dart` |
| Ratings, planner, media, maps, prediction, reports and AI UI | `app/lib/showcase_screen.dart` |
| Database client and streams | `app/lib/core/supabase_data.dart` |
| Local classifier | `app/lib/core/book_classifier.dart` |
| PostgreSQL tables, functions and access policies | `supabase/migrations/` |
| OTP, GraphQL and Gemini backend | `supabase/functions/` |
| Tailwind and GSAP Studio | `web-demo/src/` |
| Tests | `app/test/`, `backend/sql-tests/` |
| Local checks and Android build | `scripts/check-and-build.sh` |
| CI configuration | `.github/workflows/android.yml` |

## Build and checks

Install Flutter, Node.js, Java and the Android SDK. The classroom build was recorded with Flutter 3.47.9 and Android minimum API 24.

1. Run `npm ci` in `web-demo` and `backend/sql-tests`.
2. Run `flutter pub get` in `app`.
3. Run `npm run build` in `web-demo` to bundle Reading Studio.
4. In `app`, run `flutter analyze` and `flutter test`.
5. Build with `flutter build apk --debug --dart-define-from-file=config/firebase.android.json`.

The local wrapper defaults to `.tools/flutter/bin/flutter`; set `FLUTTER_BIN` to your Flutter executable when using `scripts/check-and-build.sh` elsewhere. Cloud-backed features require the configured existing backend, internet and an authorized user. Source availability does not grant administrative access to the cloud project.

## Backend and data

The active library backend uses Supabase PostgreSQL, Storage and Edge Functions, with Firebase user identity. Migration files document the schema. Older Firebase database implementation files are retained as development history. Apply migrations only to an intentionally configured new development project; do not rerun them on the existing live database.

## Security

Firebase client configuration and Supabase publishable keys identify client services; database access is protected by user JWTs and policies. Never publish service-account private keys, SMTP passwords, Gemini secrets, privileged database keys or local credential files. These belong in private local storage or server secrets.

## Documentation

- [Teacher feature demonstration](docs/TEACHER_DEMO.bn.md)
- [Test evidence](docs/TEST_EVIDENCE.md)
- [Changes](CHANGELOG.md)
- [Development history](PROJECT_PROGRESS.md)

Historical planning notes describe earlier stages; use this README and the current implementation for the present architecture. Sample educational media credits are included in `output/media/`.
