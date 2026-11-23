import {test} from 'node:test';
import assert from 'node:assert/strict';
import {emailOtpSessionHandler} from '../../supabase/functions/_shared/email-otp-session.ts';
function fixture(overrides={}) {
 const calls=[];
 const deps={
  verifyEmailSession:async token=>{assert.equal(token,'valid-session');return {email:'Reader@Example.com',confirmed:true,anonymous:false}},
  findFirebaseUser:async email=>{calls.push(['lookup',email]);return {uid:'existing-owner',disabled:false}},
  createFirebaseUser:async email=>{calls.push(['create',email]);return {uid:'new-owner',disabled:false}},
  markEmailVerified:async uid=>calls.push(['verified',uid]),
  createFirebaseToken:async uid=>{calls.push(['token',uid]);return 'private-custom-token'},...overrides,
 };
 const request=new Request('https://example.test',{method:'POST',headers:{authorization:'Bearer valid-session'},body:JSON.stringify({uid:'attacker',email:'attacker@example.com'})});
 return {calls,request,handler:emailOtpSessionHandler(deps)};
}
test('email OTP bridge preserves existing UID and trusts only verified session email',async()=>{
 const f=fixture();const response=await f.handler(f.request);
 assert.equal(response.status,200);
 assert.deepEqual(f.calls,[['lookup','reader@example.com'],['verified','existing-owner'],['token','existing-owner']]);
 assert.equal((await response.json()).customToken,'private-custom-token');
 assert.equal(response.headers.get('cache-control'),'no-store');
});
test('missing, invalid, unverified and anonymous sessions cannot issue Firebase tokens',async()=>{
 const f=fixture();assert.equal((await f.handler(new Request('https://example.test',{method:'POST'}))).status,401);
 assert.equal((await f.handler(new Request('https://example.test'))).status,405);
 const invalid=fixture({verifyEmailSession:async()=>{throw Error('expired')}});
 assert.equal((await invalid.handler(invalid.request)).status,401);assert.deepEqual(invalid.calls,[]);
 for(const changes of [{confirmed:false},{anonymous:true},{email:''}]) {
  const f=fixture({verifyEmailSession:async()=>({email:'a@example.com',confirmed:true,anonymous:false,...changes})});
  assert.equal((await f.handler(f.request)).status,403);assert.deepEqual(f.calls,[]);
 }
 const disabled=fixture({findFirebaseUser:async()=>({uid:'blocked',disabled:true})});
 assert.equal((await disabled.handler(disabled.request)).status,403);assert.deepEqual(disabled.calls,[]);
});
test('new OTP user is created once and concurrent creation reuses existing account',async()=>{
 const f=fixture({findFirebaseUser:async()=>null});
 assert.equal((await f.handler(f.request)).status,200);
 assert.deepEqual(f.calls,[['create','reader@example.com'],['verified','new-owner'],['token','new-owner']]);
 let checks=0;
 const concurrent=fixture({findFirebaseUser:async()=>++checks===1?null:{uid:'winner',disabled:false},createFirebaseUser:async()=>{throw Error('already exists')}});
 assert.equal((await concurrent.handler(concurrent.request)).status,200);
 assert.deepEqual(concurrent.calls,[['verified','winner'],['token','winner']]);
 const unavailable=fixture({findFirebaseUser:async()=>{throw Error('secret server failure')}});
 const response=await unavailable.handler(unavailable.request);
 assert.equal(response.status,503);assert.ok(!(await response.text()).includes('secret server failure'));
});
