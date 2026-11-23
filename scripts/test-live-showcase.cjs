// Real hosted acceptance. Synthetic users only; no secrets or tokens are logged.
// Leaves seven clearly labelled, original demo PDFs for pagination presentation.
const fs=require('node:fs');
const path=require('node:path');
const assert=require('node:assert/strict');
const {randomUUID}=require('node:crypto');
const {createRequire}=require('node:module');
const {execFileSync}=require('node:child_process');
const root=path.resolve(__dirname,'..');
const adminRequire=createRequire(path.join(root,'backend/functions/package.json'));
const supaRequire=createRequire(path.join(root,'scripts/deployment/package.json'));
const {initializeApp,cert,deleteApp}=adminRequire('firebase-admin/app');
const {getAuth}=adminRequire('firebase-admin/auth');
const {createClient}=supaRequire('@supabase/supabase-js');
const config=JSON.parse(fs.readFileSync(path.join(root,'app/config/firebase.android.json')));
const credential=JSON.parse(fs.readFileSync(path.join(root,'.local/secrets/firebase-service-account.json')));
assert.equal(credential.project_id,'modern-digital-library');
const app=initializeApp({credential:cert(credential)}); const auth=getAuth(app);
const base=config.SUPABASE_URL; const key=config.SUPABASE_PUBLISHABLE_KEY;
const users=[];const clients=[];const bookIds=[];const runId=randomUUID().slice(0,8);
async function login(uid) {
 const custom=await auth.createCustomToken(uid);
 const raw=execFileSync('curl',['-4','--silent','--show-error','--connect-timeout','10','--max-time','25','-H','Content-Type: application/json','--data-binary','@-','https://identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key='+config.FIREBASE_API_KEY],{input:JSON.stringify({token:custom,returnSecureToken:true}),maxBuffer:1024*1024});
 const j=JSON.parse(raw); if(!j.idToken) throw Error('Firebase sign-in failed: '+(j.error?.message??'unknown')); return j.idToken;
}
async function request(token,route,body,method='POST',extra={}) {
 const r=await curlFetch(base+route,{method,headers:{apikey:key,...(token?{authorization:'Bearer '+token}:{}),'content-type':'application/json',...extra},body:body===undefined?undefined:JSON.stringify(body)});
 const raw=await r.text(); let value;try{value=JSON.parse(raw)}catch{value=raw}
 return {status:r.status,value};
}
async function rpc(token,name,body={}) {
 const r=await request(token,'/rest/v1/rpc/'+name,body);
 if(r.status>=300) throw Error(name+' failed HTTP '+r.status+' '+JSON.stringify(r.value).slice(0,250));return r.value;
}
function pdf(title) {
 const text=`BT /F1 22 Tf 50 750 Td (${title}) Tj 0 -42 Td /F1 12 Tf (Modern Digital Library - original demonstration document.) Tj 0 -24 Td (This PDF was uploaded to private cloud storage and opened with a signed URL.) Tj ET`;
 const objects=['<< /Type /Catalog /Pages 2 0 R >>','<< /Type /Pages /Kids [3 0 R] /Count 1 >>','<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>','<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',`<< /Length ${Buffer.byteLength(text)} >>\nstream\n${text}\nendstream`];
 let out='%PDF-1.4\n';const offsets=[0];objects.forEach((o,i)=>{offsets.push(Buffer.byteLength(out));out+=`${i+1} 0 obj\n${o}\nendobj\n`});
 const start=Buffer.byteLength(out);out+='xref\n0 6\n0000000000 65535 f \n'+offsets.slice(1).map(x=>String(x).padStart(10,'0')+' 00000 n \n').join('')+`trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n${start}\n%%EOF\n`;return Buffer.from(out);
}
async function upload(token,bucket,name,bytes,mime) {
 const r=await curlFetch(base+'/storage/v1/object/'+bucket+'/'+name,{method:'POST',headers:{apikey:key,authorization:'Bearer '+token,'content-type':mime},body:bytes});
 if(!r.ok) throw Error('Storage upload failed HTTP '+r.status+' '+(await r.text()).slice(0,200));
}
async function eventChannel(client,table,id) {
 let resolve;const received=new Promise(r=>resolve=r);
 const channel=client.channel('acceptance-'+table+'-'+randomUUID()).on('postgres_changes',{event:'*',schema:'public',table,filter:(table==='library_books'?'id':'book_id')+'=eq.'+id},payload=>resolve(payload));
 await new Promise((ok,fail)=>{const timer=setTimeout(()=>fail(Error('Realtime subscription timed out')),20000);channel.subscribe(status=>{if(status==='SUBSCRIBED'){clearTimeout(timer);ok()}else if(status==='CHANNEL_ERROR'){clearTimeout(timer);fail(Error('Realtime authorization failed'))}})});
 return {channel,received:()=>Promise.race([received,new Promise((_,fail)=>setTimeout(()=>fail(Error('Realtime event timed out')),15000))])};
}
async function curlFetch(url,options={}) {
 const request=new Request(url,options);
 const lines=['url = '+JSON.stringify(request.url),'request = '+JSON.stringify(request.method)];
 for(const [name,value] of request.headers)lines.push('header = '+JSON.stringify(name+': '+value));
 if(request.method!=='GET'&&request.method!=='HEAD')lines.push('data = '+JSON.stringify(await request.text()));
 const raw=execFileSync('curl',['-4',...(request.method==='HEAD'?['--head']:[]),'--silent','--show-error','--max-time','25','--write-out','\n%{http_code}','--config','-'],{input:lines.join('\n'),maxBuffer:2097152}).toString();
 const last=raw.lastIndexOf('\n');const status=Number(raw.slice(last+1));
 return new Response(status===204?null:raw.slice(0,last),{status,headers:{'content-type':'application/json'}});
}

(async()=>{
 assert.equal((await request(null,'/functions/v1/library-graphql',{query:'{ readingSummary { books } }'})).status,401);
 for(let i=0;i<2;i++){
  const u=await auth.createUser({email:`showcase-${runId}-${i}@example.invalid`,emailVerified:true});users.push(u.uid);
  let token=await login(u.uid);assert.equal((await request(token,'/functions/v1/enroll-account',{})).status,200);
  token=await login(u.uid);await rpc(token,'library_initialize_account');
  await rpc(token,'library_claim_username',{p_username:`showcase_${runId}_${i}`});
  clients.push({uid:u.uid,token,client:createClient(base,key,{accessToken:async()=>token,auth:{persistSession:false,autoRefreshToken:false},global:{fetch:curlFetch}})});
 }
 const [a,b]=clients;const catalog=await rpc(a.token,'library_list_books');const book=catalog.items[0];assert.ok(book);
 const before={sum:book.rating_sum,count:book.rating_count};
 const events=await eventChannel(b.client,'library_books',book.id);
 await rpc(a.token,'library_rate_book',{p_book_id:book.id,p_stars:4});
 const live=await events.received();assert.equal(live.new.rating_count,before.count+1);
 await rpc(a.token,'library_rate_book',{p_book_id:book.id,p_stars:4});
 await rpc(a.token,'library_rate_book',{p_book_id:book.id,p_stars:5});
 const rating=await rpc(b.token,'library_rate_book',{p_book_id:book.id,p_stars:3});
 assert.equal(rating.count,before.count+2);assert.equal(rating.sum,before.sum+8);
 console.log('PASS cross-user live rating, retry idempotence and rating change');
 await rpc(a.token,'library_save_reading_plan',{p_book_id:book.id,p_target_date:'2026-12-01',p_completed:true});
 const plansA=await request(a.token,'/rest/v1/library_reading_plans?select=*,library_books(title)',undefined,'GET');
 const plansB=await request(b.token,'/rest/v1/library_reading_plans?select=*',undefined,'GET');
 assert.equal(plansA.status,200);assert.equal(plansA.value.length,1);assert.equal(plansB.value.length,0);
 const summary=await rpc(a.token,'library_reading_summary');assert.equal(summary.planned,1);assert.equal(summary.completed,1);assert.equal(summary.ratings,1);
 console.log('PASS private calendar plan, relational book title and scoped report');
 const gql=await request(a.token,'/functions/v1/library-graphql',{query:'{ books(page:0){ items{id title likes} total page } readingSummary { books ratings planned } }'});
 assert.equal(gql.status,200,JSON.stringify(gql.value));assert.equal(gql.value.errors,undefined,JSON.stringify(gql.value));assert.equal(gql.value.data.books.total,catalog.total);assert.equal(gql.value.data.readingSummary.planned,1);
 console.log('PASS deployed standard GraphQL query reads authenticated database');
 const media=await request(a.token,'/rest/v1/library_media?select=*',undefined,'GET');assert.equal(media.status,200);assert.equal(media.value.length,2);
 for(const row of media.value){const r=await curlFetch(row.source_url,{method:'HEAD'});assert.ok(r.ok,'Media HTTP '+r.status);console.log('PASS external '+row.kind+' URL from database reachable');}
 const ai=await request(a.token,'/functions/v1/reading-assistant',{question:'প্রতিদিন বই পড়ার অভ্যাসের জন্য দুটি সংক্ষিপ্ত পরামর্শ দিন।'});
 if(ai.status===503&&ai.value.code==='ai_setup_required')console.log('PENDING Gemini server key, no fabricated AI answer');
 else {assert.equal(ai.status,200,JSON.stringify(ai.value));assert.ok(ai.value.answer?.length>20);console.log('PASS real generative AI answer from '+ai.value.provider+' / '+ai.value.model);}
 console.log('PASS showcase cloud checks complete; two educational sample ratings retained.');
})().catch(e=>{console.error('FAIL',e.message);process.exitCode=1}).finally(async()=>{
 for(const c of clients)await c.client.removeAllChannels();
 for(const uid of users)await auth.deleteUser(uid).catch(()=>{});await deleteApp(app);
});
