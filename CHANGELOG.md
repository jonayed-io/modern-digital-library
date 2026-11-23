# Changelog

## 2026-11-09
- খালি project folder পরীক্ষা করে original requirements-এর ভিত্তিতে বাংলা পরিকল্পনা সংরক্ষণ।
- আটটি backend feature, acceptance tests, database/storage design এবং এক মাসের priority roadmap অন্তর্ভুক্ত।
- PROJECT_PROGRESS ও TASKS তৈরি; application feature completion 0% রাখা হয়েছে।
- কোনো existing গুরুত্বপূর্ণ file delete/replace করা হয়নি। App/backend code বা deployed configuration তৈরি হয়নি; আগে মূল development approval প্রয়োজন।

## 2026-11-09 — Development শুরু
- ব্যবহারকারীর অনুমোদন রেকর্ড; বিদ্যমান planning files backup করে কাজ শুরু।
- Firebase configuration, Firestore/index rules ও closed Storage rules তৈরি।
- App Check-protected callable handlers: account initialization, username availability/claim, book reaction, all-device logout।
- Firebase-backed Flutter email auth/verification/reset, username এবং logout screens-এর source যোগ; Android runtime যাচাই বাকি।
- Backend TypeScript build ও ১০টি local test পাস (৩ unit + ৭ emulator integration/rules)।
- gRPC dependency সংশোধন; production audit 0; development tooling-এ 13 moderate findings বাকি।
- Flutter/Android tools download শুরু; APK বা live SMS/FCM সফল হওয়ার দাবি নেই।
- Flutter 3.47.9/Dart 3.13.7 চালু; Android scaffold বিদ্যমান source না বদলে যোগ।
- Flutter analyze 0 issue, ১ widget test এবং debug Dart/assets bundle build সফল; এটি APK নয়।
- Android tools archive checksum matched ও extract; platform/build-tools installation এখনও চলছে।
- OS backup বন্ধ, debug-only emulator cleartext এবং debug-key release signing সরানো হয়েছে।

- Firebase project modern-digital-library ও Android registration নিশ্চিত; client config validate/copy এবং matching Flutter defines সংরক্ষণ। Auth providers/database/cloud deployment যাচাই বাকি।

- Email/Password provider enabled ও Google provider saved screenshot অনুযায়ী রেকর্ড। Project-local debug certificate তৈরি ও keytool দিয়ে SHA-1/SHA-256 যাচাই; Gradle debug signing path যুক্ত। APK certificate/cloud OAuth যাচাই বাকি।

- Updated Google OAuth client config validated against generated debug SHA-1; old client JSON backed up before update. Live Google login not tested.

- No-card constraint recorded; official sources compared. Proposed Firebase Auth + Supabase Free path documented; no migration/deletion or paid upgrade performed. Real SMS remains unresolved.

## 2026-11-09 — Supabase foundation
- User removed Phone verification requirement; legacy gate removed and tests updated/re-run.
- Supabase Free Mumbai project and Firebase third-party integration confirmed; public client key saved and read-only connectivity HTTP 200.
- Flutter supabase_flutter adapter, role bootstrap client, SQL username/reaction/session/notes RLS foundation and server-only bootstrap function added. No cloud schema/function deployment yet.
- Eight PostgreSQL/bootstrap tests, Deno check, ten legacy backend tests, Flutter analysis/setup test and Dart/assets build passed. First native APK build in progress; no APK success claimed.
- Existing code/config/source preserved with backups; credential provisioning and cross-provider session limitations documented.

Firebase server credential downloaded by user, project/type checked and saved owner-only in ignored .local/secrets; secret env file prepared for Supabase server secret storage. No credential contents printed, committed, bundled or uploaded yet.


## 0.4.0 — 2026-11-23

Added live stars, private date-based reading plans, embedded DB-sourced audio/video, map/GPS screen, trained offline topic classifier, scoped PDF report, bundled GSAP/Tailwind Reading Studio, authenticated standard GraphQL and real server-side Gemini reading assistant. Refreshed Material3 green/gold interface. Added actual Git history and checked local Android build pipeline plus GitHub Actions workflow source. Preserved numeric email OTP and prior Firebase UIDs. SAP Crystal Reports remains unimplemented; native phone acceptance pending.
