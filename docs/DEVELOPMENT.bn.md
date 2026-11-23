# Development setup ও বর্তমান সীমা

Development অনুমোদিত: ৯ নভেম্বর ২০২৬। এই নথির command developer-এর জন্য; ব্যবহারকারীকে একসঙ্গে এগুলো করতে হবে না।

## Backend

`backend/functions`-এ `npm ci`, `npm test`। Root থেকে `sh scripts/test-backend.sh` চালালে demo project-এর Auth/Firestore emulator-এ integration/rules tests চলবে। প্রকৃত cloud project এই পরীক্ষায় ব্যবহার করা যাবে না। Local test tools-এর জন্য Node >=24.12 প্রয়োজন; Functions deployment runtime Node 22, তাই deployment-এর আগে Node 22 build/runtime check-ও প্রয়োজন।

Implemented endpoints: initializeAccount, checkUsername, claimUsername, setBookReaction, logoutAllDevices। Cloud callable-এ App Check enforced; Firebase CLI local emulator-এ তা বন্ধ। Email/password/Google/phone login Firebase Authentication SDK দিয়ে হবে; custom password database নেই। Google/phone-এর app UI implementation বাকি।

Verified email-এর ID token refresh করার পর initializeAccount call করতে হবে। Phone-linked account ছাড়া reaction endpoint reject করবে। প্রথম username claim-এর পর rename বন্ধ। Availability ফল কেবল পরামর্শ; transaction claim চূড়ান্ত। Reaction request-এ desired value -1/0/1 দিতে হবে; retry-এ একই মান পাঠাতে হবে।

Cloud region প্রাথমিকভাবে asia-south1। Actual database/bucket region চূড়ান্ত করার আগে latency/availability ও billing যাচাই করতে হবে। Cloud deployment হয়নি। Firebase project alias ইচ্ছাকৃতভাবে রাখা হয়নি যাতে ভুল project-এ deploy না হয়।

## নিরাপত্তার অবস্থা

সব database client writes বন্ধ; এখন কেবল server functions দিয়ে implemented mutations সম্ভব। Published books ও public profile verified active account পড়তে পারে। Private profile/notification owner-only। accountAccess server-only; session cutoff বা disabled account rules দিয়ে বন্ধ হয়।

Storage পুরোপুরি বন্ধ আছে। Upload validation/quarantine বাস্তবায়নের আগে upload খুলবেন না। এটি completed upload feature নয়। Comments, replies, private reader data writes এবং notification worker এখনো তৈরি হয়নি।

rateLimits-এর expiresAt field-এর জন্য cloud deployment-এর সময় Firestore TTL policy চালু করতে হবে। TTL cleanup তাৎক্ষণিক নয়; rate-limit correctness TTL deletion-এর ওপর নির্ভর করে না। Username availability enumeration ঠেকাতে verified account, App Check ও per-user quota আছে; বড় deployment-এর আগে project-wide abuse monitoring লাগবে।

logoutAllDevices server reads cutoff ও refresh token revocation করে; app-side local cache/file cleanup app implementation-এর সঙ্গে যুক্ত হবে। একই second-এ নতুন sign-in হলে cutoff-এর কারণে আবার sign-in প্রয়োজন হতে পারে।

## Cloud কাজের পরবর্তী ধাপ

Google/Firebase account-এ project তৈরি ও billing ব্যবহারকারী নিজে করবেন। এরপর project ID দিয়ে app registration, Android signing fingerprints, providers, SMS region policy, rules/index deploy, App Check, FCM এবং real device পরীক্ষা করা হবে। Secret/OTP/password chat-এ পাঠাতে হবে না।

## Flutter local checks

SDK: `.tools/flutter/bin/flutter` (3.47.9); Dart 3.13.7। App directory-তে pub get/analyze/test ও `build bundle --debug --target-platform=android-arm64` সফল। Native APK build/install আলাদা এবং বাকি। বড় Git history fetch এড়াতে এই checkout-এ command-এর সঙ্গে `--no-version-check` ব্যবহার করা হচ্ছে; SDK source patch করা হয়নি।

Local emulator app চালাতে USE_FIREBASE_EMULATORS=true build define এবং Android emulator-এর জন্য EMULATOR_HOST=10.0.2.2 লাগবে। Release-এ emulator flag থাকলে bootstrap reject করবে। Production-এ FIREBASE_PROJECT_ID, FIREBASE_APP_ID, FIREBASE_API_KEY ও FIREBASE_MESSAGING_SENDER_ID define লাগবে। Firebase client API key server secret নয়; Admin keys কখনো এসব define-এ দেবেন না। Actual project configuration পাওয়া গেলে নিরাপদ reproducible build script যোগ করা হবে।

App package ID: dev.modernlibrary.modern_digital_library। Production release signing এখনো configured নয়। SDK platform 36/build-tools 36 install চলছে; commandline tools-এর launcher Android CLI download করে।
