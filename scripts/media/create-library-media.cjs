// Original Bengali library lessons. Synthetic local Bengali narration, no copied media.
const fs=require('node:fs'),path=require('node:path'),{execFileSync}=require('node:child_process');
const {chromium}=require('../../web-demo/node_modules/playwright-core');
const ffmpeg=require('ffmpeg-static');
const root=path.resolve(__dirname,'../..'),out=path.join(root,'output/media'),tmp=path.join(root,'tmp/media');
fs.mkdirSync(out,{recursive:true});fs.mkdirSync(tmp,{recursive:true});
const videos=[
{slug:'reading-habit-bn-v1',title:'বই পড়ার অভ্যাস: ছোট শুরু, নিয়মিত পড়া',slides:[
 ['একটি বই, প্রতিদিন একটু','সময় ঠিক করুন','পাঁচ মিনিট দিয়ে শুরু করুন','বই পড়ার অভ্যাস গড়তে প্রতিদিন অনেক পৃষ্ঠা পড়া জরুরি নয়। একটি নির্দিষ্ট সময় ঠিক করুন। যেমন, রাতের খাবারের পরে পাঁচ মিনিট পড়বেন। ফোনের নোটিফিকেশন বন্ধ করুন এবং বইটি হাতের কাছে রাখুন। ছোট লক্ষ্য দিয়ে শুরু করলে নিয়মিত পড়া সহজ হয়।'],
 ['পড়ুন, ভাবুন, লিখুন','একটি প্রশ্ন নিয়ে পড়ুন','নিজের ভাষায় একটি বাক্য লিখুন','পড়ার আগে একটি প্রশ্ন ভাবুন। অধ্যায়টি থেকে কী জানতে চান? পড়া শেষে বই বন্ধ করে একটি বাক্যে মূল কথাটি লিখুন। কোনো অংশ বুঝতে অসুবিধা হলে আবার পড়ুন। নিজের ভাষায় ব্যাখ্যা করলে বোঝার ঘাটতি খুঁজে পাওয়া যায়।'],
 ['পরিকল্পনায় রাখুন অগ্রগতি','বই খুলে তারিখ বাছুন','পড়া শেষ হলে চিহ্ন দিন','আমাদের লাইব্রেরি অ্যাপে বই খুলে পড়ার পরিকল্পনার ক্যালেন্ডারে একটি তারিখ বেছে নিতে পারেন। পড়া শেষ হলে সেটি চিহ্ন দিন। ছোট একটি নিয়মিত অভ্যাস বড় লক্ষ্যের দিকে এগিয়ে নেয়। এটি বাংলা কৃত্রিম কণ্ঠে তৈরি মৌলিক শিক্ষামূলক ভিডিও।']
]},
{slug:'upload-book-bn-v1',title:'লাইব্রেরিতে নিজের PDF বই যোগ করার নিয়ম',slides:[
 ['আপনার বই, সবার পাঠ','বই যোগ করুন চাপুন','নাম, লেখক ও বিষয় লিখুন','নিজের লেখা অথবা শেয়ার করার অনুমতি আছে এমন বই যোগ করুন। লাইব্রেরি খুলে বই যোগ করুন বোতাম চাপুন। বইয়ের নাম, লেখক এবং সংক্ষিপ্ত বিবরণ লিখুন। বিষয় তালিকা থেকে উপযুক্ত বিষয় নির্বাচন করুন।'],
 ['সঠিক ফাইল নির্বাচন','PDF অথবা EPUB বাছুন','বই ১০ MB, প্রচ্ছদ ৫ MB পর্যন্ত','ফাইলের ধরন হিসেবে পি ডি এফ অথবা ই পাব বেছে নিন। বইয়ের ফাইল নির্বাচন করুন। ফাইলের আকার দশ মেগাবাইটের মধ্যে রাখুন। চাইলে পাঁচ মেগাবাইটের মধ্যে একটি প্রচ্ছদের ছবি দিতে পারেন। শুধু নাম বদলে কোনো ফাইলের ধরন পরিবর্তন হয় না।'],
 ['প্রকাশ করুন, খুলে দেখুন','Upload ও প্রকাশ করুন','নতুন বই খুলে যাচাই করুন','সব তথ্য ঠিক থাকলে আপলোড ও প্রকাশ করুন বোতাম চাপুন। কাজ শেষ হলে তালিকায় বইটি দেখুন। বই খুলে নিজের ফাইলটি পড়তে পারছেন কি না যাচাই করুন। প্রকাশিত বই অন্য যাচাইকৃত ব্যবহারকারীও দেখতে পারবেন। এটি আমাদের অ্যাপ ব্যবহারের মৌলিক নির্দেশিকা।']
]},
{slug:'discussion-rating-bn-v1',title:'বই নিয়ে আলোচনা, Like এবং Star Rating',slides:[
 ['পড়ার আনন্দ ভাগ করুন','বই খুলে আলোচনা লিখুন','ভদ্র ও বিষয়সংশ্লিষ্ট থাকুন','একটি বই পড়ার পরে আপনার ভালো লাগা অথবা একটি প্রশ্ন আলোচনা অংশে লিখতে পারেন। অন্য পাঠকের কথার উত্তর দিন। ভদ্র ভাষা ব্যবহার করুন। ব্যক্তিগত তথ্য প্রকাশ করবেন না। অনুমতি ছাড়া অন্যের দীর্ঘ লেখা কপি করবেন না।'],
 ['Live পরিবর্তন দেখুন','দুই অ্যাকাউন্টে একই বই খুলুন','Comment ও Like বদলে দেখুন','লাইভ পরিবর্তন দেখানোর জন্য দুইটি ফোনে আলাদা অ্যাকাউন্ট দিয়ে একই বই খুলুন। এক ফোন থেকে মন্তব্য করুন। অন্য ফোনে নতুন মন্তব্য দেখুন। লাইক অথবা ডিসলাইক বদলে সংখ্যার পরিবর্তন দেখাতে পারেন। এর জন্য ইন্টারনেট সংযোগ প্রয়োজন।'],
 ['আপনার মূল্যায়ন দিন','১ থেকে ৫টি Star বাছুন','পরে চাইলে Rating বদলান','বইয়ের রেটিং অংশে এক থেকে পাঁচটি তারা বেছে নিন। আপনার মত বদলালে রেটিং পরিবর্তন করতে পারেন। একই ব্যবহারকারী বারবার চাপলে নতুন রেটিং হিসেবে সংখ্যা বাড়ে না। গড় রেটিং অন্য পাঠককে বই বেছে নিতে সাহায্য করতে পারে।']
]}
];
const audios=[
{slug:'library-welcome-bn-v1',title:'শুনুন: মডার্ন ডিজিটাল লাইব্রেরির পরিচয়',text:'মডার্ন ডিজিটাল লাইব্রেরিতে স্বাগতম। এখানে বই খুঁজতে পারেন, বিষয় অনুযায়ী তালিকা বেছে নিতে পারেন এবং নিজের অনুমতিযুক্ত বই যোগ করতে পারেন। একটি বই খুলে অন্য পাঠকের সঙ্গে আলোচনা করুন, লাইক দিন এবং রেটিং দিন। পড়ার পরিকল্পনায় তারিখ ঠিক করুন। রিডিং স্পেস থেকে শিক্ষামূলক ভিডিও, অডিও এবং পড়ার অগ্রগতি দেখতে পারবেন। এই পরিচিতিটি মৌলিক বাংলা লেখা থেকে কৃত্রিম কণ্ঠে তৈরি। আনন্দ নিয়ে পড়ুন, আর যা শিখলেন তা নিজের ভাষায় প্রকাশ করুন।'},
{slug:'window-seat-story-bn-v1',title:'ছোট গল্প পাঠ: জানালার পাশের আসন',text:'জানালার পাশের আসন। এটি একটি মৌলিক কাল্পনিক গল্প। প্রতিদিন বিকেলে নীলা লাইব্রেরির জানালার পাশে বসত। একদিন দেখল, আসনটিতে একটি নতুন ছেলে বসে আছে। তার হাতে বন্ধ একটি বই। নীলা পাশের টেবিলে বসে পড়ল। একটু পরে ছেলেটি জিজ্ঞেস করল, কোন বই দিয়ে শুরু করব? নীলা বলল, যে প্রশ্নের উত্তর খুঁজছ, সেখান থেকেই শুরু করো। দুজনে মিলে নদী নিয়ে একটি গল্প খুঁজে পেল। পরদিন নীলা নিজের পাশের আসন থেকে ব্যাগ সরিয়ে রাখল। জানালার বাইরের দৃশ্য একই ছিল। কিন্তু তার কাছে লাইব্রেরিটা যেন একটু বড় হয়ে গেল।'},
{slug:'reading-reflection-bn-v1',title:'পড়ার অনুশীলন: একটি ভাবনা, একটি প্রশ্ন',text:'আজকের পড়ার অনুশীলনে স্বাগতম। আপনার পছন্দের বই থেকে একটি ছোট অংশ পড়ুন। তারপর একটু থামুন। মনে করার চেষ্টা করুন, লেখক কী বলতে চেয়েছেন। নিজের ভাষায় একটি বাক্য বলুন। এবার এমন একটি প্রশ্ন ভাবুন, যার উত্তর এখনো পরিষ্কার নয়। প্রশ্নটি লিখে রাখুন অথবা বইয়ের আলোচনা অংশে অন্য পাঠককে জিজ্ঞেস করুন। সব কথা একবারে বুঝতে না পারা স্বাভাবিক। আবার পড়া, প্রশ্ন করা এবং নিজের উদাহরণ খোঁজা শেখার অংশ। এই অনুশীলনটি আমাদের লাইব্রেরির জন্য মৌলিকভাবে লেখা এবং কৃত্রিম বাংলা কণ্ঠে পাঠ করা হয়েছে।'}
];
function run(args){execFileSync(ffmpeg,['-hide_banner','-loglevel','error','-y',...args],{stdio:'pipe',timeout:180000});}
function speak(text,name){const txt=path.join(tmp,name+'.txt'),aiff=path.join(tmp,name+'.aiff');fs.writeFileSync(txt,text);execFileSync('/usr/bin/say',['-v','Piya','-r','140','-f',txt,'-o',aiff],{timeout:120000});return aiff;}
function slideHtml(v,s,index){return `<html lang="bn"><meta charset="utf-8"><style>*{box-sizing:border-box}body{margin:0;width:960px;height:540px;background:linear-gradient(125deg,#123a31,#315e4c);color:#fff;font-family:'Kohinoor Bangla',Arial,sans-serif;padding:48px 65px}.brand{font:600 14px Arial;letter-spacing:3px;color:#edce91}h1{font-size:46px;line-height:1.3;margin:38px 0 24px;max-width:760px}.line{font-size:27px;line-height:1.7;color:#eef2ed}.line span{color:#edce91;margin-right:16px}.bottom{position:absolute;bottom:32px;left:65px;right:65px;border-top:1px solid #87a38a;padding-top:16px;display:flex;justify-content:space-between;font-size:15px;color:#d1ded4}.number{position:absolute;right:65px;top:48px;font:600 17px Arial;color:#edce91}</style><div class="brand">MODERN DIGITAL LIBRARY</div><div class="number">${index+1} / 3</div><h1>${s[0]}</h1><div class="line"><span>01</span>${s[1]}</div><div class="line"><span>02</span>${s[2]}</div><div class="bottom"><span>নিজস্ব শিক্ষামূলক ভিডিও · বাংলা কৃত্রিম কণ্ঠ</span><span>পড়ুন · শিখুন · আলোচনা করুন</span></div></html>`}
(async()=>{
 const browser=await chromium.launch({executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',headless:true});
 const manifest=[];
 try{const page=await browser.newPage({viewport:{width:960,height:540},deviceScaleFactor:1});
 for(const v of videos){const parts=[];for(const [i,s] of v.slides.entries()){
  const name=v.slug+'-'+i,png=path.join(tmp,name+'.png'),part=path.join(tmp,name+'.mp4');
  await page.setContent(slideHtml(v,s,i));await page.evaluate(()=>document.fonts.ready);await page.screenshot({path:png});
  const audio=speak(s[3],name);run(['-loop','1','-framerate','15','-i',png,'-i',audio,'-c:v','libx264','-tune','stillimage','-preset','veryfast','-crf','25','-profile:v','baseline','-level','3.0','-pix_fmt','yuv420p','-c:a','aac','-ar','44100','-ac','1','-b:a','64k','-shortest',part]);parts.push(part);
 }
 const list=path.join(tmp,v.slug+'-concat.txt');fs.writeFileSync(list,parts.map(p=>"file '"+p+"'").join('\n'));
 const file=v.slug+'.mp4';run(['-f','concat','-safe','0','-i',list,'-c','copy','-movflags','+faststart',path.join(out,file)]);
 manifest.push({slug:v.slug,file,title:v.title,kind:'video',credit:'Modern Digital Library · নিজস্ব বাংলা পাঠ · কৃত্রিম কণ্ঠ (Piya)',transcript:v.slides.map(s=>s[3]).join('\n\n')});console.log('Created video:',file);
 }
 for(const a of audios){const file=a.slug+'.mp3';run(['-i',speak(a.text,a.slug),'-c:a','libmp3lame','-ar','44100','-ac','1','-b:a','96k',path.join(out,file)]);manifest.push({slug:a.slug,file,title:a.title,kind:'audio',credit:'Modern Digital Library · নিজস্ব বাংলা পাঠ · কৃত্রিম কণ্ঠ (Piya)',transcript:a.text});console.log('Created audio:',file);}
 fs.writeFileSync(path.join(out,'manifest.json'),JSON.stringify(manifest,null,2));
 }finally{await browser.close()}
})().catch(e=>{console.error(e.message);process.exitCode=1});
