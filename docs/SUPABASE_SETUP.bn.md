# Supabase hybrid setup — বর্তমান অবস্থা

Firebase project: modern-digital-library
Supabase project ref: wifoldjrgtltiibdsasr
URL: https://wifoldjrgtltiibdsasr.supabase.co
Region: ap-south-1 (Mumbai); Free plan; project screenshot-এ Healthy।

## User scope change

৯ নভেম্বর ২০২৬: ব্যবহারকারী স্পষ্টভাবে Phone verification বাদ দিয়েছেন। Email verification ও Google login থাকবে। Existing Firebase Phone provider cloud-এ Enabled রয়ে যেতে পারে, কিন্তু অ্যাপের কোনো community/reaction action-এর জন্য phone বাধ্যতামূলক নয়। কোনো real SMS পাঠানো/খরচ করা হবে না।

## Saved client configuration

app/config/firebase.android.json-এ Firebase ও Supabase-এর public build defines আছে। Publishable key অ্যাপে ব্যবহারের উপযোগী; service-role/secret/API admin key নয়। Firebase ID token accessToken callback দিয়ে Supabase-এ যায়; আলাদা Supabase email/password session তৈরি হয় না। Auth এখনও Firebase।

Third-Party Auth-এ modern-digital-library Enabled screenshot-এ নিশ্চিত। শুধু এটি চালু করলেই user authenticated database role পায় না। bootstrap-account Edge Function verified Firebase user-কে authenticated custom claim দেয়, তারপর app token refresh করে library_initialize_account RPC call করে।

## Cloud deployment বাকি

1. Supabase CLI/dashboard দিয়ে migration 202611090001_library_foundation.sql dedicated project-এ apply করা। এটি নতুন library_* objects তৈরি করে; পূর্বের libroai project স্পর্শ করা যাবে না।
2. bootstrap-account function deploy। verify_jwt=false শুধু legacy gateway verification-এর জন্য; function নিজে Firebase Admin signature/revocation এবং App Check দুটোই যাচাই করে।
3. Firebase service account credential server secret FIREBASE_SERVICE_ACCOUNT_JSON-এ বসানো। JSON app/APK/git/chat/source backup-এ নয়। Credential project ID runtime-এ যাচাই হয়।
4. Firebase App Check registration ও debug/release provider setup। Current app uses Play Integrity, so a sideloaded development build may require debug-provider configuration before live testing. Type-check pass মানে attestation pass নয়।
5. Live test: email verification, role provisioning, RLS, username, reaction, account disable/cutoff। Google sign-in app code, storage, comments ও notifications এখনও বাকি।

## Database security model

Firebase UID text; Supabase UUID assumption নেই। Every policy additionally checks Firebase issuer, audience, verified email, role and per-user account state. Default table grants revoked, only necessary grants added। Public RPC mutations are SECURITY DEFINER with fixed empty search_path, identity gates and request quotas। Username unique constraint; per-user advisory lock for immutable claim; reaction row lock and desired-state counters। Notes owner-only RLS।

library_logout_all invalidates library database sessions by auth_time cutoff; it currently does not revoke Firebase refresh tokens in the cardless path. Old Firebase callable has real Firebase revocation, but is not deployed on free Firebase. Complete cross-provider logout/revocation semantics need a trusted edge route and tests before sign-off. Realtime already-open channels, Storage signed URLs and token expiry/cutoff handling require additional feature-specific tests.

Admin disable must update library account_access and Firebase Auth coherently; externally disabled Firebase tokens may remain valid in third-party APIs until expiry unless that policy is propagated. No admin UI/route exists yet. Do not claim instant third-party revocation without testing it.

Rate limit rows need scheduled cleanup after deployment; counters do not depend on cleanup to reject requests. Bootstrap uses verified App Check/JWT and idempotent claim write; distributed bootstrap abuse/rate controls still need review. No privileged admin roles should be stored in these bootstrap-written Firebase custom claims; keep future admin authorization in trusted database roles.

## Local verification

- backend/sql-tests: 5 PostgreSQL/PGlite tests + 3 bootstrap handler tests passed. PGlite uses real PostgreSQL semantics but simulated Supabase auth.jwt/roles, a single connection and no hosted API. Multi-connection locking and Realtime are not verified by this suite.
- Bootstrap handler dependency tests mock Firebase verification; actual SDK signatures/App Check must be tested after deployment.
- Deno check with strict config and saved deno.lock passed for bootstrap-account.
- Flutter analyze no issues; widget test 1 passed; config-based Dart/assets bundle build passed with ANDROID_HOME pointing to .tools/android-sdk. This is not an APK.
- Legacy Firebase 3 unit + 7 emulator tests re-ran successfully after phone requirement removal.
- Public Supabase auth settings endpoint returned HTTP 200 with provided publishable key. OpenAPI root endpoint returned Secret API key required; we did not supply or request a secret for that probe. No user data/schema written to cloud.

Logs: artifacts/test-results/postgres-foundation.log, edge-typecheck.log, flutter-supabase-*.log, backend-no-phone.log।

## Build commands (developer)

From app directory, set ANDROID_HOME to absolute project/.tools/android-sdk. Use Flutter with --no-version-check and --dart-define-from-file=config/firebase.android.json. GRADLE_USER_HOME can point to project/.cache/gradle. Never enable Firebase emulator flag in release.
