# Modern Digital Library

An Android digital-library application built with Flutter and Dart.

**Student:** Mohammad Jonayed  
**Student ID:** 23701054  
**Documented version:** 0.4.4 (build 8)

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
