# কার্ড ছাড়া Backend — যাচাই ও প্রস্তাব

তারিখ: ৯ নভেম্বর ২০২৬। ব্যবহারকারীর payment card নেই; Firebase paid upgrade করা হবে না। এটি research decision/proposal, implemented migration নয়।

## যাচাই করা বর্তমান অবস্থা

Firebase project modern-digital-library; Email/Password এবং Google Enabled screenshots-এ দেখা গেছে। Phone Enabled এবং SMS allow-list Bangladesh-only save ব্যবহারকারী জানিয়েছেন। Default Firestore database asia-south1 তৈরি screenshot-এ নিশ্চিত; published initial rules deny all client reads/writes। Storage UI Blaze billing requirement দেখিয়েছে।

## প্রস্তাবিত পথ

Flutter app + existing Firebase Authentication (email verification/reset/Google) + Supabase Free PostgreSQL/Storage/Realtime/Edge Functions। Firebase project/code/Firestore মুছব না। Supabase project creation এবং integration proof-এর পর new adapter/migrations যোগ করতে হবে; পুরোনো backend গুরুত্বপূর্ণ files wholesale replace নয়।

Supabase-এর official Firebase third-party auth integration বিদ্যমান। Integration-এর জন্য project trust configuration, role=authenticated server-controlled custom claim এবং refreshed Firebase ID token দরকার। Firebase UID PostgreSQL UUID হিসেবে ধরে নেওয়া যাবে না; auth.jwt()->>'sub' ভিত্তিক text ownership/RLS design প্রয়োজন। Role claim client দিতে পারবে না। Firebase Admin operations করার trusted server route ও least-privilege secret storage পরীক্ষা ছাড়া architecture ready নয়। Admin key/APK/chat-এ নয়।

Firestore ও PostgreSQL-এ একই primary user data dual-write নয়; proposed new data source একটিই হবে Supabase। Firestore initial deny rules রেখে empty project সংরক্ষণ হবে। Existing Functions logic username/reaction/session acceptance tests port করতে হবে; PostgreSQL unique constraints, atomic RPC, RLS এবং database-backed concurrency tests লাগবে। পুরোনো Firebase tests পাস মানে নতুন backend পাস নয়।

Free allowance research: 500 MB database/project, 1 GB storage, 5 GB egress, 500,000 Edge invocations এবং 2 million Realtime messages; 200 peak Realtime connections। Quota/provider policy বদলাতে পারে; project signup-এ Free plan/card requirement বাস্তবে যাচাই করতে হবে। এক সপ্তাহ inactivity-তে Free project pause হতে পারে; university demo-এর আগে awake/restore availability পরীক্ষা জরুরি। Unlimited/free production SLA দাবি নয়।

Private buckets, owner/admin-scoped RLS, signed access, quarantined uploads/validated publication, user-session cutoff ও restricted realtime channels অপরিহার্য। FCM sending edge-side trusted credentials দিয়ে করতে হবে, app-এর ভেতরে নয়।

## কেন এখন পুরো Auth Supabase-এ সরাচ্ছি না

Supabase default email service team-member addresses-এ সীমিত এবং বর্তমানে 2 email/hour; সাধারণ user-এর real verification/reset-এর জন্য custom SMTP দরকার। Firebase email Auth রাখা email infrastructure-এর বাড়তি dependency কমায়। Hybrid setup-এর claim/authorization complexity integration test-এ যাচাই করতে হবে।

## অমীমাংসিত SMS requirement

Firebase verification SMS Blaze-only। Supabase phone auth-এর আলাদা SMS provider লাগে। Appwrite-এও real SMS billed; mock number শুধু test। তাই no-card/no-payment অবস্থায় live Bangladesh SMS delivery নিশ্চিত করার কোনো validated ব্যবস্থা নেই। Local SMS provider/mobile balance/university-sponsored billing ভবিষ্যতে ব্যবহারকারী চাইলে পৃথক গবেষণা করা যাবে; availability/payment support/price অনুমান নয়। Phone verification feature অসম্পূর্ণই থাকবে যতক্ষণ real delivery+OTP linking/security tests পাস না করে। User permission ছাড়া requirement বাদ বা fake verified status নয়।

## পরবর্তী ধাপ

প্রথম user action: Supabase dashboard signup/sign-in, Free project option-এর screenshot। এরপর প্রয়োজনীয় একেকটি ধাপ। Cloud account ছাড়া code/config testable adapter/migration এগোনো সম্ভব, কিন্তু নতুন backend complete দাবি নয়।

## Official sources

- https://supabase.com/pricing
- https://supabase.com/docs/guides/platform/billing-on-supabase
- https://supabase.com/docs/guides/auth/third-party/firebase-auth
- https://supabase.com/docs/guides/auth/third-party/overview
- https://supabase.com/docs/guides/auth/auth-smtp
- https://supabase.com/docs/guides/auth/phone-login
- https://firebase.google.com/docs/auth/limits
- https://appwrite.io/docs/advanced/billing/phone-otp
