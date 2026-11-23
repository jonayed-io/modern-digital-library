// No real mail is sent. Admin-generated fixture OTPs exercise the real Auth
// verification/one-use checks, then bridge to Firebase without changing UIDs.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {randomUUID}=require('node:crypto');
const {createRequire}=require('node:module');
const {execFileSync}=require('node:child_process');
// This laptop's Node HTTPS route intermittently times out. curl's IPv4 route
// is stable; all credentials/body remain on stdin, never command-line arguments.
async function curlFetch(url,options={}) {
 const request=new Request(url,options);
 const lines=['url = '+JSON.stringify(request.url),'request = '+JSON.stringify(request.method)];
 for(const [name,value] of request.headers)lines.push('header = '+JSON.stringify(name+': '+value));
 if(request.method!=='GET'&&request.method!=='HEAD')lines.push('data = '+JSON.stringify(await request.text()));
 const raw=execFileSync('curl',['-4','--silent','--show-error','--max-time','25','--write-out','\n%{http_code}','--config','-'],{input:lines.join('\n'),maxBuffer:2097152}).toString();
 const last=raw.lastIndexOf('\n');const status=Number(raw.slice(last+1));
 return new Response(status===204?null:raw.slice(0,last),{status,headers:{'content-type':'application/json'}});
}
const root=path.resolve(__dirname,'..');
const ar=createRequire(path.join(root,'backend/functions/package.json'));
const sr=createRequire(path.join(root,'scripts/deployment/package.json'));
const {initializeApp,cert,deleteApp}=ar('firebase-admin/app');const {getAuth}=ar('firebase-admin/auth');
const {createClient}=sr('@supabase/supabase-js');
const config=JSON.parse(fs.readFileSync(path.join(root,'app/config/firebase.android.json')));
const credentials=JSON.parse(fs.readFileSync(path.join(root,'.local/secrets/firebase-service-account.json')));
const keys=JSON.parse(fs.readFileSync(path.join(root,'.local/secrets/supabase-otp-test-keys.json'))).keys;
const key=keys.find(k=>k.name==='service_role')?.api_key??keys.find(k=>k.type==='secret')?.api_key;
assert.ok(key);assert.equal(credentials.project_id,'modern-digital-library');
assert.equal(config.SUPABASE_URL,'https://wifoldjrgtltiibdsasr.supabase.co');
const app=initializeApp({credential:cert(credentials)});const auth=getAuth(app);
const admin=createClient(config.SUPABASE_URL,key,{auth:{persistSession:false,autoRefreshToken:false},global:{fetch:curlFetch}});
const client=createClient(config.SUPABASE_URL,config.SUPABASE_PUBLISHABLE_KEY,{auth:{persistSession:false,autoRefreshToken:false},global:{fetch:curlFetch}});
const fixtures=[];
async function bridge(token) {
 const response=await curlFetch(config.SUPABASE_URL+'/functions/v1/email-otp-session',{
  method:'POST',headers:{apikey:config.SUPABASE_PUBLISHABLE_KEY,...(token?{authorization:'Bearer '+token}:{}),'content-type':'application/json'},
  body:JSON.stringify({uid:'attacker-uid',email:'ignored@example.invalid'}),signal:AbortSignal.timeout(20000),
 });
 return {status:response.status,body:await response.json()};
}
function firebaseLogin(token) {
 const raw=execFileSync('curl',['-4','--silent','--show-error','--max-time','25','-H','Content-Type: application/json','--data-binary','@-','https://identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key='+config.FIREBASE_API_KEY],{input:JSON.stringify({token,returnSecureToken:true}),maxBuffer:1048576});
 const result=JSON.parse(raw);assert.ok(result.idToken,'Firebase rejected custom token');
 // signInWithCustomToken's REST response need not include localId. The signed
 // Firebase ID token returned by that endpoint identifies the actual user.
 const claims=JSON.parse(Buffer.from(result.idToken.split('.')[1],'base64url').toString());
 return {...result,localId:claims.sub};
}
(async()=>{
 assert.equal((await bridge()).status,401);assert.equal((await bridge('not-a-session')).status,401);
 const forged=[{alg:'HS256',typ:'JWT'},{iss:config.SUPABASE_URL+'/auth/v1',aud:'authenticated',sub:randomUUID(),exp:Math.floor(Date.now()/1000)+600}].map(p=>Buffer.from(JSON.stringify(p)).toString('base64url')).join('.')+'.forged-signature';
 assert.equal((await bridge(forged)).status,401);
 console.log('PASS missing and invalid sessions rejected by deployed OTP bridge');
 for(const existing of [true,false]) {
  const email=`library-otp-test-${randomUUID()}@example.invalid`;
  const fixture={email};fixtures.push(fixture);
  if(existing) {const user=await auth.createUser({email,emailVerified:false});fixture.firebaseUid=user.uid;}
  const generated=await admin.auth.admin.generateLink({type:'magiclink',email});
  assert.equal(generated.error,null,'Failed to generate fixture OTP');fixture.supabaseUid=generated.data.user.id;
  const code=generated.data.properties.email_otp;assert.match(code,/^\d{6}$/,'Hosted OTP length is not 6 yet');
  const wrong=await client.auth.verifyOtp({email,token:code==='000000'?'111111':'000000',type:'email'});
  assert.ok(wrong.error);console.log('PASS wrong code rejected by hosted Auth');
  const verified=await client.auth.verifyOtp({email,token:code,type:'email'});assert.equal(verified.error,null);
  const session=verified.data.session;assert.ok(session);
  const replay=await client.auth.verifyOtp({email,token:code,type:'email'});assert.ok(replay.error);
  const swapped=await bridge(session.access_token);assert.equal(swapped.status,200,JSON.stringify(swapped.body));
  const firebase=firebaseLogin(swapped.body.customToken);
  if(existing) assert.equal(firebase.localId,fixture.firebaseUid,'Existing Firebase UID changed');
  else fixture.firebaseUid=firebase.localId;
  const user=await auth.getUser(fixture.firebaseUid);assert.equal(user.email,email);assert.equal(user.emailVerified,true);
  console.log(existing?'PASS existing UID preserved after real OTP verification and Firebase sign-in':'PASS new OTP account creates a verified Firebase account');
  await auth.updateUser(fixture.firebaseUid,{disabled:true});
  assert.equal((await bridge(session.access_token)).status,403);
  console.log('PASS disabled Firebase account cannot bypass block with email OTP');
 }
 console.log('PASS hosted OTP security acceptance; email inbox delivery still needs user confirmation.');
})().catch(e=>{console.error('FAIL',e.message);process.exitCode=1}).finally(async()=>{
 for(const fixture of fixtures) {
  if(fixture.firebaseUid) {
   const user=await auth.getUser(fixture.firebaseUid).catch(()=>null);
   if(user?.email===fixture.email&&user.email.startsWith('library-otp-test-'))await auth.deleteUser(user.uid);
  }
  if(fixture.supabaseUid) {
   const result=await admin.auth.admin.getUserById(fixture.supabaseUid);
   if(result.data.user?.email===fixture.email)await admin.auth.admin.deleteUser(fixture.supabaseUid);
  }
 }
 await client.removeAllChannels();await admin.removeAllChannels();await deleteApp(app);
});
