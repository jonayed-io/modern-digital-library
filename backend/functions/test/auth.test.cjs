const {test, before, after} = require('node:test');
const assert = require('node:assert/strict');
const {initializeApp, deleteApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore} = require('firebase-admin/firestore');

if (!process.env.FIREBASE_AUTH_EMULATOR_HOST || !process.env.FIRESTORE_EMULATOR_HOST) {
  throw new Error('Both Auth and Firestore emulators are required.');
}
process.env.GCLOUD_PROJECT = 'demo-modern-library';
process.env.GOOGLE_CLOUD_PROJECT = 'demo-modern-library';
const app = initializeApp({projectId:'demo-modern-library'},'auth-test');
const auth = getAuth(app);
const db = getFirestore(app);
const endpoints = require('../lib/index');
let uid, token, otherUid, otherToken;

async function signIn(email) {
  const result = await fetch(`http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-key`, {
    method:'POST', headers:{'Content-Type':'application/json'},
    body:JSON.stringify({email,password:'Testing-Only-Password123!',returnSecureToken:true})
  });
  const body = await result.json();
  assert.ok(result.ok, JSON.stringify(body));
  return body.idToken;
}
function request(uid, token, data={}) {
  return {auth:{uid,token:{}},data,rawRequest:{headers:{authorization:`Bearer ${token}`}}};
}
before(async () => {
  const suffix = Date.now();
  const user = await auth.createUser({email:`reader-${suffix}@example.test`,password:'Testing-Only-Password123!',emailVerified:true});
  uid = user.uid;
  token = await signIn(user.email);
  const other = await auth.createUser({email:`unverified-${suffix}@example.test`,password:'Testing-Only-Password123!'});
  otherUid = other.uid;
  otherToken = await signIn(other.email);
});
after(async () => {
  for (const id of [uid,otherUid]) if(id) await auth.deleteUser(id);
  await deleteApp(app);
  await Promise.all(require('firebase-admin/app').getApps().map(deleteApp));
});

test('JWT, verified email, no-phone access and all-device logout are enforced by handlers', async () => {
  await assert.rejects(endpoints.initializeAccount.run({data:{},rawRequest:{headers:{}}}),{code:'unauthenticated'});
  await assert.rejects(endpoints.initializeAccount.run(request(uid,'forged-token')),{code:'unauthenticated'});
  await assert.rejects(endpoints.initializeAccount.run(request(otherUid,otherToken)),{code:'permission-denied'});
  assert.deepEqual(await endpoints.initializeAccount.run(request(uid,token)),{initialized:true});
  await db.doc(`accountAccess/${uid}`).update({disabled:true});
  await endpoints.initializeAccount.run(request(uid,token));
  assert.equal((await db.doc(`accountAccess/${uid}`).get()).get('disabled'),true);
  await assert.rejects(endpoints.checkUsername.run(request(uid,token,{username:'blocked_reader'})),{code:'permission-denied'});
  await db.doc(`accountAccess/${uid}`).update({disabled:false});
  assert.equal((await endpoints.checkUsername.run(request(uid,token,{username:'auth_reader'}))).available,true);
  await endpoints.claimUsername.run(request(uid,token,{username:'auth_reader'}));
  await db.doc('books/auth_book').set({status:'published',likes:0,dislikes:0});
  assert.equal((await auth.getUser(uid)).phoneNumber,undefined);
  assert.equal((await endpoints.setBookReaction.run(request(uid,token,{bookId:'auth_book',value:1}))).likes,1);
  await endpoints.logoutAllDevices.run(request(uid,token));
  await assert.rejects(endpoints.checkUsername.run(request(uid,token,{username:'another_reader'})));
  assert.ok((await db.doc(`accountAccess/${uid}`).get()).get('revokeBefore') > 0);
});
