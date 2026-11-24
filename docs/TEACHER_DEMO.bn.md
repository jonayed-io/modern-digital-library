# ম্যামের Feature checklist — v0.4.0

তালিকা ২ থেকে শুরু হয়েছে: মোট **২২টি শর্ত**। এই নথিতে implementation এবং বাস্তব ফোনে পরীক্ষা আলাদা রাখা হয়েছে। পুরোনো বই/ব্যবহারকারী/ফাইল সংরক্ষিত। ফোন OTP নেই; email-এর ৬ সংখ্যার OTP দিয়ে login।

| নং | শর্ত | অ্যাপে কোথায় / প্রমাণ |
|---|---|---|
| 2 | Realtime commenting | বই খুলে আলোচনা; দ্বিতীয় ব্যবহারকারীর comment স্বয়ংক্রিয় আসে; hosted WebSocket পরীক্ষা পাস |
| 3 | Like/dislike live count | বইয়ের বিস্তারিত; transaction ও দ্বিতীয় ব্যবহারকারীর live event পরীক্ষা পাস |
| 4 | Unique username | অ্যাকাউন্টে নাম টাইপ; debounced DB lookup ও concurrent uniqueness পরীক্ষা পাস |
| 5 | Email verification | Gmail-এ numeric OTP; wrong/replay code rejected; user inbox delivery confirmed |
| 6 | Multiple textboxes/dropdowns | Upload: নাম, লেখক, বিবরণ, বিষয় ও PDF/EPUB নির্বাচন; catalog search/category |
| 7 | Realtime rating | বই খুলে ১–৫ star; বদলালে গড়/count লাইভ; double-tap/retry সংখ্যা বাড়ায় না |
| 8 | Pagination | Catalog: প্রতি page ৬ বই, আগের/পরের page; real REST পরীক্ষা পাস |
| 9 | Embedded media | Reading Space → শেখার মিডিয়া; Supabase table থেকে video/audio URL; app-এ player, play/pause/seek |
| 10 | Google map/location | Reading Space → মানচিত্র; Google iframe; অনুমতি দিলে GPS update; অবস্থান DB-তে সেভ হয় না |
| 11 | Session/JWT | Firebase SDK persistent session; verified JWT, logout/all-device cutoff |
| 12 | On-device ML equivalent | Reading Space → বিষয় অনুমান; ফোনে trained Naive Bayes; TFLite দাবি নয়; ৪০ training + ১০ ছোট held-out উদাহরণ |
| 13 | Upload/cloud/display | Private Supabase Storage: cover image, PDF/EPUB; signed URL, second-user access tested |
| 14 | Datepicker | বইয়ে পড়ার তারিখ বাছুন; পরিকল্পনায় নিজের লক্ষ্য/পড়া শেষ চিহ্ন |
| 15 | GSAP | Reading Studio-তে actual bundled GSAP entrance/bar animations; reduced-motion সম্মান করে |
| 16 | Tailwind CSS | একই Reading Studio-তে compiled Tailwind v4; Flutter native screens Material3 |
| 17 | Git/workflow | প্রকৃত Git repository ও কাজের commits; Vite build; নতুন মিথ্যা পুরোনো history তৈরি হয়নি |
| 18 | GraphQL | Reading Space → GraphQL catalog; deployed standard GraphQL schema/query; verified JWT required |
| 19 | REST API | Supabase PostgREST RPC; list_books, username, comments, ratings; real hosted tests |
| 20 | Crystal Report | **বাকি।** PDF reading report আছে; SAP Crystal Reports runtime/.rpt integration নেই। ম্যামের অনুমতি ছাড়া PDF-কে Crystal বলা যাবে না |
| 21 | Modern frontend | Flutter native Android + ছোট embedded Reading Studio |
| 22 | Build/deployment pipeline | scripts/check-and-build.sh: backend tests → Studio build → Flutter analyze/tests → APK; GitHub workflow source আছে, remote GitHub run হয়নি |
| 23 | Generative AI | Reading Space → AI পাঠ সহকারী; Gemini key server-only; real hosted acceptance-এর ফল TEST_EVIDENCE-এ দেখুন |

## ফোনে ৫–৭ মিনিটের প্রদর্শন

1. পুরোনো অ্যাপ uninstall না করে নতুন APK install করুন; পুরোনো session/data থাকবে। Login দেখাতে logout করে Gmail OTP দিন।
2. Username টাইপ করে availability দেখান; সংরক্ষিত নাম থাকলে নতুন অ্যাকাউন্টে demo করুন।
3. Catalog search, category, next page দেখান। নিজের অনুমতিযুক্ত PDF ও cover দিয়ে বই প্রকাশ করুন। নতুন বই অন্য verified account-ও দেখতে পাবে।
4. একই বই দুই ফোন/দুই account-এ খুলে comment, like/dislike ও rating বদলে live update দেখান।
5. বইয়ে পড়ার তারিখ দিন; Reading Space → পরিকল্পনা ও রিপোর্ট খুলুন। PDF share/export দেখান।
6. Reading Space → লাইব্রেরি-সম্পর্কিত বাংলা ভিডিও/অডিও play করুন; মানচিত্রে Location অনুমতি দিন; বিষয় অনুমানে biology/chemistry বা প্রযুক্তি লিখুন।
7. Reading Studio-তে animation, report count; GraphQL catalog এবং AI-কে ছোট পড়াশোনার প্রশ্ন করুন।

নেটওয়ার্ক দরকার: login, catalog, cloud files, live updates, map, media, AI। বিষয় অনুমানের model ফোনেই চলে। Sample বইগুলো original demonstration PDF, আসল বাণিজ্যিক বই নয়। নিজের বই দিলে সেই ফাইল খোলে।

## সৎ সীমা

এটি classroom debug APK, store release নয়। PDF/EPUB external reader দিয়ে খোলে; পূর্ণ in-app reader/offline library এখনো নেই। ML ছোট শিক্ষামূলক classifier। AI পুরো PDF পড়েছে এমন দাবি করে না, প্রথম ছয়টি catalog item-এর metadata পায়; free provider quota/availability প্রযোজ্য। নতুন native media/GPS/share/WebView-এর চূড়ান্ত গ্রহণযোগ্যতা ফোনে install-এর পরে নিশ্চিত করতে হবে।

SAP Crystal runtime Windows-ভিত্তিক পৃথক পরিবেশ চায়; বর্তমান Mac/Flutter/free stack-এ সেটি চালু নেই। PDF বিকল্প গ্রহণযোগ্য কি না ম্যামের সিদ্ধান্ত প্রয়োজন।


## ২৫ নভেম্বর: বিষয়সংশ্লিষ্ট বাংলা মিডিয়া

পুরোনো Butterfly ও SoundHelix নমুনা ছয়টি নিজস্ব library-learning media দিয়ে প্রতিস্থাপিত। Reading Space → শেখার মিডিয়া থেকে বই পড়ার অভ্যাস, PDF upload এবং comment/rating-এর তিনটি slide video; library introduction, original short story ও reading reflection-এর তিনটি audio পাওয়া যায়। বাংলা narration কৃত্রিম Piya voice; credit-এ স্পষ্টভাবে লেখা। নতুন APK প্রয়োজন নেই; screen ছেড়ে আবার খুললে DB list reload হয়। ভিডিও ৫৩–৫৬ সেকেন্ড, অডিও ৩৬–৪২ সেকেন্ড; প্রতিটি ১ MB-এর কম।

ম্যামকে বিষয়সংশ্লিষ্ট উদাহরণ দেখাতে “বই পড়ার অভ্যাস: ছোট শুরু, নিয়মিত পড়া” ভিডিও এবং “ছোট গল্প পাঠ: জানালার পাশের আসন” অডিও চালান। Browser cloud playback/seek পাস; Android ফোনে একবার চালিয়ে দেখা বাকি।
