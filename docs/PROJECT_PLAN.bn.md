# বাস্তবায়ন পরিকল্পনা

> বর্তমান সংশোধন (৯ নভেম্বর ২০২৬): Phone verification ব্যবহারকারী বাদ দিয়েছেন। কার্ড ছাড়া backend-এর বর্তমান পথ Firebase Auth + Supabase Free। নিচের মূল পরিকল্পনার ঐতিহাসিক Firebase-only/phone অংশের চেয়ে এই সংশোধন এবং docs/SUPABASE_SETUP.bn.md অগ্রাধিকার পাবে।

তারিখ: ৯ নভেম্বর ২০২৬। এটি design proposal; কোনো feature বাস্তবায়নের দাবি নয়। Deadline ব্যবহারকারীর কাছ থেকে নিশ্চিত করতে হবে; আপাতত অনুমোদনের পর এক মাসের development window ধরা হয়েছে।

## প্রযুক্তি নির্বাচন

প্রস্তাব: Flutter/Dart Android app, Riverpod state management, Firebase Authentication, Cloud Firestore, Cloud Storage, TypeScript Cloud Functions, Firebase Cloud Messaging (FCM), App Check/Play Integrity এবং Emulator Suite। Admin panel প্রথমে একই app-এর admin-only অংশ হবে; আলাদা website প্রথম release-এ নয়।

Flutter + Firebase: authentication, realtime streams, storage এবং Android push এক ecosystem-এ থাকায় integration কম; এক মাসের academic MVP-এর জন্য নির্বাচিত। Security নিজে থেকে নিশ্চিত হয় না: rules, validation ও negative tests বাধ্যতামূলক।

Flutter + Supabase: PostgreSQL, relational constraints, RLS ও realtime ভালো বিকল্প। তবে phone verification-এর SMS provider এবং mobile push-এর আলাদা integration প্রয়োজন। Billing গ্রহণযোগ্য না হলে বাস্তব খরচ ও provider availability পুনরায় দেখে সিদ্ধান্ত নিতে হবে; SMS পুরোপুরি বিনা খরচের প্রতিশ্রুতি দেওয়া যাবে না।

Kotlin + Firebase: Android-only app-এর ভালো বিকল্প; reader ও polished admin interface-সহ নির্দিষ্ট সময়ের জন্য একক Flutter UI codebase প্রস্তাব করছি। নিজের JWT server + SQL + object storage চালালে session, SMS, deployment ও maintenance-এর বাড়তি দায়িত্ব পড়ে; এই deadline-এ এড়িয়ে চলা সুবিধাজনক।

## প্রয়োজনীয় software ও account

MacBook Air M1 দিয়ে Android build করা সম্ভব। প্রয়োজন: Apple Silicon-compatible Flutter SDK, Android Studio, Android SDK, compatible JDK, Node.js-এর supported version, Firebase CLI এবং Google/Firebase account। Emulator-এর বদলে USB Android phone ব্যবহার করলে কম memory খরচ হবে। Google Play account APK demo বা সরাসরি installation-এর জন্য প্রয়োজন নেই; Play Store release আলাদা কাজ।

শুরুর পরীক্ষা: Flutter/Dart/Firebase CLI/adb command পাওয়া যায়নি; Android Studio ও সাধারণ Android SDK location পাওয়া যায়নি। Node/npm ও java launcher পাওয়া গেছে; Java runtime/version এখনো যাচাই করা হয়নি। অন্য location-এ installation থাকতে পারে।

Firebase Cloud Storage-এর জন্য Blaze billing প্রয়োজন। SMS, Functions, database reads, storage ও download usage-এর খরচ থাকতে পারে। Budget alerts খরচ বন্ধ করে না; quotas, upload limits, SMS country restrictions এবং monitoring লাগবে। Account/billing চালুর কাজ ব্যবহারকারী নিজে করবেন; password, OTP বা service-account secret chat-এ দেবেন না।

## আটটি বাধ্যতামূলক feature ও যাচাই

| Feature | বাস্তব ব্যবস্থা | গ্রহণযোগ্যতার পরীক্ষা |
|---|---|---|
| Secure session/JWT | Firebase ID token ও SDK-managed refresh; Functions-এ identity/role validation; sensitive action-এ revocation check/re-auth; local ও all-device logout আলাদা | expired/forged/revoked token reject; logout-এর পর private cache ও download সরানো; server-side access বন্ধের policy পরীক্ষা |
| Unique username | 3–24 lowercase ASCII letters/digits/underscore; input normalize; প্রায় 400ms debounce-সহ server availability lookup; rate limit; transaction দিয়ে username claim | একই নাম দুই account একসঙ্গে নিলে কেবল একটিই পাবে; stale response বাতিল; offline-এ unavailable নয়, unknown দেখাবে |
| Email ও phone verification | email link; Android phone OTP একই UID-তে link; resend cooldown; Google provider linking ও collision recovery | বাস্তব email link এবং বাস্তব Android-এ SMS; wrong/expired OTP reject; emulator result live SMS success হিসেবে গণনা হবে না |
| Secure uploads | owner-scoped avatar; admin-only staged cover/PDF/EPUB; rules-এ size/type check; backend file signature/EPUB ZIP validation, limits ও quarantine; validated হলে publish | অন্য owner-এর write/read deny; fake MIME, oversize file, invalid EPUB reject; অসম্পূর্ণ upload প্রকাশ নয় |
| Comments/replies | paginated Firestore listeners; এক স্তরের reply; server validate parent/book/author; moderation ও rate limits | দুই device-এ add/edit/moderation update; অন্যের comment edit deny; reconnect ও duplicate handling |
| Like/dislike live count | প্রতি target+UID-তে এক reaction; Functions transaction-এ previous/next state ও aggregate count একসঙ্গে update; count stream | concurrent users, rapid toggles, retry-এ double-count নয়; unlike ও dislike-switch-এ সঠিক হিসাব |
| Notifications | per-user private inbox + transactional outbox; retry-safe worker দিয়ে FCM; read/unread; device token rotation ও logout cleanup | দুই account-এ সঠিক recipient; duplicate event-এ duplicate inbox নয়; Android permission ও background delivery পরীক্ষা; push delivery তাৎক্ষণিক হওয়ার নিশ্চয়তা নয় |
| Privacy/security | deny-by-default Firestore/Storage rules; public/private profile আলাদা; server-only roles/counts; App Check, least-privilege IAM, secret management | A user B-এর notes/history/phone/email/download metadata পড়তে পারবে না; member admin হতে পারবে না; unauthenticated requests ও abusive payload deny |

Firebase ID token JWT হলেও নিজস্ব password/token database তৈরি করা হবে না। Admin SDK security rules bypass করে, তাই প্রতিটি Function-এ authorization প্রয়োজন। শুধু client-side hidden button access control নয়। Revoked ID token কিছু direct-service path-এ expiry পর্যন্ত কার্যকর থাকতে পারে; sensitive routes server-এ যাচাই এবং rules-এ disabled/session cutoff policy দিয়ে পরীক্ষা করতে হবে।

Email ও phone ব্যক্তিগত থাকবে। Email verification-এর পর browsing/reading, phone verification-এর পর community posting—এটি প্রস্তাবিত access policy; development-এর আগে চূড়ান্ত করা হবে। Phone OTP আলাদা second account তৈরি করবে না। Google-verified email-এর status provider থেকে যাচাই করতে হবে।

Username availability advisory; claim transaction চূড়ান্ত সিদ্ধান্ত। Username document-এর পুরো তালিকা উন্মুক্ত নয়। Availability endpoint-এ শুধু boolean এবং rate limit থাকবে। প্রথম release-এ rename বন্ধ রেখে uniqueness সহজ রাখা হবে।

## Database ও storage design

- Authentication: UID, provider identity, verified email/phone; password অ্যাপ database-এ নয়।
- publicProfiles/{uid}: display name, username, approved avatar reference; email/phone নয়।
- privateUsers/{uid}: preferences এবং private account metadata; owner-only।
- usernames/{normalizedName}: server-controlled UID mapping।
- books/{bookId}, categories/{categoryId}: published catalog; draft admin-only। Book file metadata ও access policy আলাদা।
- privateUsers/{uid}/library, progress, bookmarks, notes, readingSessions, devices, notifications: প্রত্যেকটি owner-scoped subcollection।
- books/{bookId}/comments/{commentId}: parentId দিয়ে single-level replies; bounded pagination।
- reactions: deterministic target+UID document; client aggregate write বন্ধ। Reviews: প্রতি book+UID একটি rating।
- publicLists: explicit opt-in public content; personal library কখনো স্বয়ংক্রিয় public নয়।
- notificationOutbox, moderationAudit, uploadJobs: server-only operational data।
- projectProgress: admin-only verified task records; পরীক্ষার evidence ছাড়া percentage বাড়বে না।

Storage paths প্রস্তাব: avatars/{uid}/{uploadId}, staging/{uid}/{uploadId}, covers/{bookId}/{version}, books/{bookId}/{version}। PDF/EPUB download authorization authenticated SDK অথবা স্বল্পমেয়াদি authorized URL দিয়ে; স্থায়ী public token URL private file-এর জন্য নয়। Image max 5 MB, book max 50 MB প্রাথমিক সীমা; compressed EPUB-এর expanded-size/entry limitsও থাকবে। Untrusted markup/script reader-এ execute করা যাবে না। নিজের বা অনুমতিপ্রাপ্ত বই ব্যবহার হবে।

Offline files account অনুযায়ী app-private storage-এ থাকবে; logout/account switch-এ clear হবে। Offline নেওয়া বই remote revoke করে অন্যের সংরক্ষিত copy মুছে ফেলার নিশ্চয়তা নেই। Cached private data-এর logout cleanup পরীক্ষা জরুরি। Backup-এ private data ও secrets access সীমিত থাকবে।

Search প্রথম release-এ title/author normalized prefix + category filter। Firestore নিজে পূর্ণাঙ্গ full-text engine নয়; fuzzy/global full-text search আলাদা service ছাড়া দাবি করা হবে না। Recommendations শুরুতে category/rating-based হবে এবং AI নামে দেখানো হবে না।

## Login ও registration flow

Register email/password → email verification → normalized username transaction claim → profile setup → phone credential link → permission-based access। Google login একই account-এ নিরাপদ linking সহ। Forgot password, resend, account collision, cancelled flow, network failure এবং secure logout-এর বাস্তব handling থাকবে। Client পাঠানো emailVerified/phoneVerified/admin field বিশ্বাস করা যাবে না।

## UI/UX

Bottom navigation: Home, Explore, My Library, Community, Profile। Home-এ Continue Reading, Recent, Popular; empty/loading/error/offline state থাকবে। Reader-এ PDF fixed page zoom ও EPUB reflow/font size আলাদা আচরণ পাবে। Bookmarks, notes, progress-এর format locator নির্ধারণ করে reader package ছোট prototype-এ যাচাই করতে হবে। Highlights/EPUB compatibility সবচেয়ে বড় technical risk; package capability ও license না দেখে প্রতিশ্রুতি নয়। Dark/light theme, readable Bengali text, accessible contrast ও text scaling থাকবে। Admin role-এ Books, Categories, Moderation, Notifications এবং Project Progress screens থাকবে।

## এক মাসের delivery order — নির্দিষ্ট দিনের তালিকা নয়

1. প্রথম প্রায় 20% সময়: environment/build baseline, Firebase dev environment, schema, deny-by-default rules, auth, username, email/phone verification এবং security tests।
2. পরের প্রায় 30%: secure admin uploads, catalog/search, PDF+EPUB reader prototype, offline reading, progress/bookmarks/notes, personal library। Reader risk থাকলে এই phase-এই scope পুনর্মূল্যায়ন।
3. পরের প্রায় 25%: comments/replies, reactions/counts, reviews, private notifications/push, admin moderation ও verified project progress।
4. শেষ প্রায় 25%: real-device integration, rules/abuse tests, backup restore check, accessibility/performance, release APK, demo script ও academic documentation।

প্রথম release-এর মূল পরিধিতে নতুন আটটি feature, basic reader/library, admin management, rating/reviews, simple statistics ও theme থাকবে। প্রতিটি item-এর implementation এবং test budget track হবে। পুরোনো তালিকার public reading lists, detailed streak/goals/statistics, highlights, voice search, TTS, বহু ভাষার সম্পূর্ণ interface এবং AI summary/recommendation দ্বিতীয় অগ্রাধিকার; সময় ও reader support নিশ্চিত হলে যোগ হবে। কোনো অসম্পূর্ণ button-কে কার্যকর feature হিসেবে দেখানো যাবে না। সব original feature এক মাসে নিশ্চিত deliver করার দাবি বাস্তবসম্মত নয়।

## প্রস্তাবিত folder structure

```text
app/                     Flutter Android app (অনুমোদনের পর)
  lib/core/              auth, security, theme, shared services
  lib/features/          auth, catalog, reader, library, community, admin
  test/
  integration_test/
backend/functions/       TypeScript API, transactions, upload validation, FCM
backend/tests/           rules, functions, integration tests
firebase/                rules, indexes, emulator ও deployment configuration
scripts/                 verification, release ও backup helpers
artifacts/               build/test reports; secrets নয়
 docs/                   architecture, setup, test evidence ও demo guide
README.md
PROJECT_PROGRESS.md
TASKS.md
CHANGELOG.md
```

এই তালিকার app/backend folder এখনো তৈরি হয়নি। Firebase project IDs ও environment-specific configuration account setup-এর পর যোগ হবে। Admin credentials বা service-account key repository/APK-এ নয়; backend managed identity/secret store ব্যবহার করবে। Dev ও production environment আলাদা থাকবে।

## পরীক্ষা, backup ও progress

প্রথমে Flutter analyze/unit/widget checks ও emulator-backed backend/rules tests; এরপর দুটি account/দুটি device বা emulator-এ integration। Negative security tests, concurrent claims/reactions, malformed uploads, reconnect, logout cleanup এবং real SMS/FCM আলাদা evidence পাবে। Release APK build/install/smoke test ছাড়া APK ready বলা যাবে না। Local test, cloud deploy, real-device verification আলাদা status।

প্রতিটি session শুরু: progress/tasks/changelog, বিদ্যমান files ও পরিবর্তন পরীক্ষা। শেষে: code save, test command/result ও limitation লিখে next action রেকর্ড। Git history ও local timestamped backup; cloud data backup-এর schedule/cost এবং restore drill cloud setup-এর পর নির্ধারণ। Backup project folder-এর মধ্যেই নির্দিষ্ট ignored folder-এ, secrets বাদ দিয়ে; off-device backup destination পরে ব্যবহারকারী নির্ধারণ করবেন।

Completion percentage হবে গ্রহণযোগ্যতার পরীক্ষায় পাস করা weighted task / মোট agreed weighted task। বর্তমানে feature implementation 0%; planning-কে completed feature হিসেবে গণনা নয়। Deadline নিশ্চিত না হওয়া পর্যন্ত admin UI-তে বানানো remaining-days দেখানো যাবে না।

## মূল development শুরু করার আগে

ব্যবহারকারীর প্রযুক্তি/পরিধি অনুমোদন প্রয়োজন, কারণ মূল অনুরোধে আগে বিশ্লেষণ ও অনুমতি চাওয়া হয়েছে। এরপর একবারে একটি সহজ বাংলা নির্দেশনা দিয়ে account/tool setup এগোবে। প্রথমে environment যাচাই ও local build, তারপর account-dependent cloud configuration।

## যাচাই করা official references

- Flutter/Firebase: https://docs.flutter.dev/data-and-backend/firebase
- Storage billing/setup: https://firebase.google.com/docs/storage/flutter/start
- Firebase billing: https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- Session/revocation: https://firebase.google.com/docs/auth/admin/manage-sessions
- Account linking: https://firebase.google.com/docs/auth/flutter/account-linking
- Phone verification: https://firebase.google.com/docs/auth/flutter/phone-auth
- Security rules: https://firebase.google.com/docs/rules
- Transactions: https://firebase.google.com/docs/firestore/manage-data/transactions
- Aggregations: https://firebase.google.com/docs/firestore/query-data/aggregation-queries
- FCM: https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages
- Supabase phone/provider alternative: https://supabase.com/docs/guides/auth/phone-login
