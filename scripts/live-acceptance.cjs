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
 const r=await fetch(base+route,{method,headers:{apikey:key,...(token?{authorization:'Bearer '+token}:{}),'content-type':'application/json',...extra},body:body===undefined?undefined:JSON.stringify(body)});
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
 const r=await fetch(base+'/storage/v1/object/'+bucket+'/'+name,{method:'POST',headers:{apikey:key,authorization:'Bearer '+token,'content-type':mime},body:bytes});
 if(!r.ok) throw Error('Storage upload failed HTTP '+r.status+' '+(await r.text()).slice(0,200));
}
async function eventChannel(client,table,id) {
 let resolve;const received=new Promise(r=>resolve=r);
 const channel=client.channel('acceptance-'+table+'-'+randomUUID()).on('postgres_changes',{event:'*',schema:'public',table,filter:(table==='library_books'?'id':'book_id')+'=eq.'+id},payload=>resolve(payload));
 await new Promise((ok,fail)=>{const timer=setTimeout(()=>fail(Error('Realtime subscription timed out')),20000);channel.subscribe(status=>{if(status==='SUBSCRIBED'){clearTimeout(timer);ok()}else if(status==='CHANNEL_ERROR'){clearTimeout(timer);fail(Error('Realtime authorization failed'))}})});
 return {channel,received:()=>Promise.race([received,new Promise((_,fail)=>setTimeout(()=>fail(Error('Realtime event timed out')),15000))])};
}
(async()=>{
 assert.equal(new URL(base).hostname,'wifoldjrgtltiibdsasr.supabase.co');
 const anon=await request(null,'/rest/v1/rpc/library_list_books',{});assert.ok(anon.status>=400);console.log('PASS anonymous REST access denied');
 for(let i=0;i<2;i++) {
  const u=await auth.createUser({email:`library-demo-${runId}-${i}@example.invalid`,emailVerified:i===0});users.push(u.uid);
  let token=await login(u.uid);
  if(i===1) {assert.equal((await request(token,'/functions/v1/enroll-account',{})).status,403);await auth.updateUser(u.uid,{emailVerified:true});token=await login(u.uid);console.log('PASS unverified enrollment denied (fixture verification, not email-delivery test)')}
  const enroll=await request(token,'/functions/v1/enroll-account',{});assert.equal(enroll.status,200,JSON.stringify(enroll.value));
  token=await login(u.uid);await rpc(token,'library_initialize_account');
  clients.push({uid:u.uid,token,client:createClient(base,key,{accessToken:async()=>token,auth:{persistSession:false,autoRefreshToken:false}})});
 }
 console.log('PASS real Firebase JWT enrollment and authenticated REST endpoint');
 const [a,b]=clients; const name='demo_'+runId;
 const claims=await Promise.all(clients.map(c=>request(c.token,'/rest/v1/rpc/library_claim_username',{p_username:name})));
 assert.equal(claims.filter(r=>r.status===200).length,1); const loser=claims[0].status===200?b:a;
 await rpc(loser.token,'library_claim_username',{p_username:name+'_2'});
 assert.equal(await rpc(a.token,'library_username_available',{p_username:name}),false);console.log('PASS concurrent username uniqueness and availability');
 if(process.env.LIBRARY_IMAGE_ONLY==='1') {
  const png=Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=','base64');
  const imagePath=`${a.uid}/${randomUUID()}.png`;const filePath=`${a.uid}/${randomUUID()}.pdf`;
  await upload(a.token,'library-images',imagePath,png,'image/png');await upload(a.token,'library-files',filePath,pdf('Image upload demonstration'),'application/pdf');
  const id=await rpc(a.token,'library_publish_book',{p_title:'Sample 8 - Cloud image upload',p_author:'Modern Library Demo',p_category:'Technology',p_description:'Small PNG cover and original PDF uploaded to private cloud storage.',p_file_path:filePath,p_cover_path:imagePath});
  const signed=await request(b.token,'/storage/v1/object/sign/library-images/'+imagePath,{expiresIn:60});assert.equal(signed.status,200);
  const download=await fetch(base+'/storage/v1'+signed.value.signedURL);assert.equal(download.status,200);assert.deepEqual(Buffer.from(await download.arrayBuffer()),png);
  bookIds.push(id);console.log('PASS real PNG upload, published cover permission and signed image download by another user');return;
 }
 const topics=['Welcome to the Library','Reading and Learning','Science Notebook','Technology Basics','Stories and Ideas','History Notes','Study Planner'];
 for(let i=0;i<topics.length;i++) {
  const c=clients[i%2];const file=`${c.uid}/${randomUUID()}.pdf`;
  await upload(c.token,'library-files',file,pdf(topics[i]),'application/pdf');
  const id=await rpc(c.token,'library_publish_book',{p_title:'Sample '+(i+1)+' - '+topics[i],p_author:'Modern Library Demo',p_category:['General','Literature','Science','Technology','Literature','History','General'][i],p_description:'Original sample document for the classroom demonstration. Upload your own permitted books using the app.',p_file_path:file,p_cover_path:null});bookIds.push(id);
 }
 console.log('PASS private PDF cloud upload and book publication');
 const first=await rpc(a.token,'library_list_books',{p_page:0});const second=await rpc(a.token,'library_list_books',{p_page:1});
 assert.equal(first.items.length,6);assert.ok(second.items.length>=1);assert.ok(!second.items.some(x=>first.items.some(y=>y.id===x.id)));
 const filtered=await rpc(a.token,'library_list_books',{p_page:0,p_category:'Science',p_search:'Science'});assert.ok(filtered.items.length>=1);console.log('PASS real REST pagination and search/category filter');
 const book=bookIds[0]; const published=first.items.find(x=>x.id===book)??second.items.find(x=>x.id===book);
 const signed=await request(a.token,'/storage/v1/object/sign/library-files/'+published.file_path,{expiresIn:60});assert.equal(signed.status,200);
 const download=await fetch(base+'/storage/v1'+signed.value.signedURL);assert.equal(download.status,200);assert.ok((await download.text()).startsWith('%PDF'));console.log('PASS authenticated signed PDF download');
 const reactionEvents=await eventChannel(b.client,'library_books',book);
 await rpc(a.token,'library_set_book_reaction',{p_book_id:book,p_value:1});const changed=await reactionEvents.received();assert.equal(changed.new.likes,1);console.log('PASS like count received live by another user');
 await rpc(a.token,'library_set_book_reaction',{p_book_id:book,p_value:-1});await rpc(b.token,'library_set_book_reaction',{p_book_id:book,p_value:1});
 const rows=await request(a.token,'/rest/v1/library_books?id=eq.'+book+'&select=likes,dislikes',undefined,'GET');assert.deepEqual(rows.value[0],{likes:1,dislikes:1});
 const commentEvents=await eventChannel(b.client,'library_comments',book);
 const comment=await rpc(a.token,'library_add_comment',{p_book_id:book,p_body:'Sample discussion: welcome to this book.'});const update=await commentEvents.received();assert.equal(update.new.id,comment);
 await rpc(b.token,'library_add_comment',{p_book_id:book,p_body:'Sample reply: happy reading!',p_parent_id:comment});console.log('PASS real cross-user realtime comments and persisted reply');
 await rpc(a.token,'library_set_book_reaction',{p_book_id:book,p_value:0});await rpc(b.token,'library_set_book_reaction',{p_book_id:book,p_value:0});
 fs.writeFileSync(path.join(root,'.local/cloud-demo-fixtures.json'),JSON.stringify({runId,users,bookIds,created:new Date().toISOString()}),{mode:0o600});
 console.log('PASS acceptance complete; seven labelled demo PDFs retained, synthetic Firebase accounts removed next.');
})().catch(e=>{console.error('FAIL',e.message);process.exitCode=1}).finally(async()=>{
 for(const c of clients) await c.client.removeAllChannels();
 for(const uid of users) await auth.deleteUser(uid).catch(()=>{});
 await deleteApp(app);
});
