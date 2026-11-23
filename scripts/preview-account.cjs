// Temporary synthetic Firebase account for existing-screen previews only.
// No email is sent; no Supabase rows are created. Secrets stay in .local/.
const fs = require('node:fs');
const path = require('node:path');
const {randomUUID, randomBytes} = require('node:crypto');
const {createRequire} = require('node:module');
const root = path.resolve(__dirname,'..');
const localRequire = createRequire(path.join(root,'backend/functions/package.json'));
const {initializeApp,cert,deleteApp} = localRequire('firebase-admin/app');
const {getAuth} = localRequire('firebase-admin/auth');
const credentials = JSON.parse(fs.readFileSync(path.join(root,'.local/secrets/firebase-service-account.json'),'utf8'));
if(credentials.project_id !== 'modern-digital-library') throw Error('Wrong project');
const app = initializeApp({credential:cert(credentials)});
const auth = getAuth(app);
const target = path.join(root,'.local/preview-account.json');
(async()=>{
  const action=process.argv[2];
  if(action==='create') {
    if(fs.existsSync(target)) throw Error('Existing fixture must be inspected before creating another');
    const email=`preview-${randomUUID()}@example.invalid`;
    const password=randomBytes(24).toString('base64url');
    const user=await auth.createUser({email,password,emailVerified:false});
    await auth.setCustomUserClaims(user.uid,{libraryPreviewFixture:true});
    fs.writeFileSync(target,JSON.stringify({uid:user.uid,email,password}),{mode:0o600});
    console.log('Created a synthetic preview account. Credentials were not printed; no email sent.');
  } else if(action==='verify' || action==='cleanup') {
    const fixture=JSON.parse(fs.readFileSync(target,'utf8'));
    const user=await auth.getUser(fixture.uid);
    if(user.email!==fixture.email || !user.customClaims?.libraryPreviewFixture || !user.email.endsWith('@example.invalid')) throw Error('Not our synthetic fixture');
    if(action==='verify') {
      await auth.updateUser(user.uid,{emailVerified:true});
      console.log('Marked only the synthetic fixture verified to inspect the account screen; not an email-delivery test.');
    } else {
      await auth.deleteUser(user.uid);
      fs.writeFileSync(target,JSON.stringify({uid:fixture.uid,email:fixture.email,deleted:true}),{mode:0o600});
      console.log('Removed only the synthetic preview account.');
    }
  } else throw Error('Expected create, verify, or cleanup');
})().catch(()=>{console.error('Preview account action failed; no secret contents printed.');process.exitCode=1}).finally(()=>deleteApp(app));
