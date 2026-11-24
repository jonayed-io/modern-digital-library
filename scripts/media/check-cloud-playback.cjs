// Uses a temporary real account to fetch DB rows, then plays public original assets.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict'),{createRequire}=require('node:module'),{execFileSync}=require('node:child_process'),{randomUUID}=require('node:crypto');
const root=path.resolve(__dirname,'../..'),ar=createRequire(path.join(root,'backend/functions/package.json'));
const {initializeApp,cert,deleteApp}=ar('firebase-admin/app'),{getAuth}=ar('firebase-admin/auth');
const {chromium}=require('../../web-demo/node_modules/playwright-core');
const config=JSON.parse(fs.readFileSync(path.join(root,'app/config/firebase.android.json')));
const credentials=JSON.parse(fs.readFileSync(path.join(root,'.local/secrets/firebase-service-account.json')));
assert.equal(credentials.project_id,'modern-digital-library');
const app=initializeApp({credential:cert(credentials)}),auth=getAuth(app),base=config.SUPABASE_URL;
let uid,browser;
function request(route,token,body){const lines=['url = '+JSON.stringify(base+route),'request = '+JSON.stringify(body===undefined?'GET':'POST'),...['apikey: '+config.SUPABASE_PUBLISHABLE_KEY,'authorization: Bearer '+token,'content-type: application/json'].map(v=>'header = '+JSON.stringify(v))];if(body!==undefined)lines.push('data = '+JSON.stringify(JSON.stringify(body)));const raw=execFileSync('curl',['-4','--silent','--show-error','--max-time','40','--write-out','\n%{http_code}','--config','-'],{input:lines.join('\n'),maxBuffer:1048576}).toString();const n=raw.lastIndexOf('\n');return {status:Number(raw.slice(n+1)),body:JSON.parse(raw.slice(0,n))};}
async function login(){const custom=await auth.createCustomToken(uid);const raw=execFileSync('curl',['-4','--silent','--show-error','--max-time','30','-H','Content-Type: application/json','--data-binary','@-','https://identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key='+config.FIREBASE_API_KEY],{input:JSON.stringify({token:custom,returnSecureToken:true}),maxBuffer:1048576});const j=JSON.parse(raw);assert.ok(j.idToken);return j.idToken;}
(async()=>{
 uid=(await auth.createUser({email:'media-check-'+randomUUID()+'@example.invalid',emailVerified:true})).uid;
 let token=await login();assert.equal(request('/functions/v1/enroll-account',token,{}).status,200);token=await login();assert.equal(request('/rest/v1/rpc/library_initialize_account',token,{}).status,200);
 const response=request('/rest/v1/library_media?select=*&order=title',token);assert.equal(response.status,200);
 const rows=response.body.filter(r=>r.source_url.startsWith(base+'/storage/v1/object/public/library-learning-media/v1/'));
 assert.equal(rows.length,6);assert.equal(rows.filter(r=>r.kind==='video').length,3);assert.equal(rows.filter(r=>r.kind==='audio').length,3);
 assert.ok(!response.body.some(r=>/butterfly\.mp4|SoundHelix-Song-1/.test(r.source_url)));
 browser=await chromium.launch({executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',headless:true});
 const page=await browser.newPage({viewport:{width:960,height:640}});const result=[];
 for(const row of rows){await page.setContent('<body style="margin:0;background:#173f35"><'+(row.kind==='video'?'video':'audio')+' id="media" controls muted style="width:100%;max-height:540px"></'+(row.kind==='video'?'video':'audio')+'></body>');
  await page.evaluate(src=>{document.querySelector('#media').src=src},row.source_url);
  await page.waitForFunction(()=>{const m=document.querySelector('#media');return m.readyState>=2&&m.duration>10},null,{timeout:40000});
  await page.evaluate(()=>document.querySelector('#media').play());await page.waitForFunction(()=>document.querySelector('#media').currentTime>1.5,null,{timeout:20000});
  const before=await page.evaluate(()=>{const m=document.querySelector('#media');m.pause();return {duration:m.duration,frames:m.getVideoPlaybackQuality?.().totalVideoFrames??null}});
  if(row.kind==='video')assert.ok(before.frames>0);
  await page.evaluate(()=>{const m=document.querySelector('#media');m.currentTime=10;});await page.waitForFunction(()=>Math.abs(document.querySelector('#media').currentTime-10)<.5);
  result.push({title:row.title,kind:row.kind,...before,play_pause_seek:'PASS'});console.log('PASS cloud playback:',row.title);
 }
 fs.writeFileSync(path.join(root,'artifacts/test-results/library-media-cloud.json'),JSON.stringify(result,null,2));
 console.log('PASS authenticated DB list, all six cloud streams, video frames, play/pause and seek; no old unrelated seeds. Android native acceptance remains user check.');
})().catch(e=>{console.error('FAIL',e.message);process.exitCode=1}).finally(async()=>{if(browser)await browser.close();if(uid)await auth.deleteUser(uid).catch(()=>{});await deleteApp(app)});
