import { test } from 'node:test';
import assert from 'node:assert/strict';
import { bootstrapHandler } from '../../supabase/functions/_shared/bootstrap.ts';

function fixture(changes={}) {
  const writes=[];
  const deps={
    verifyIdToken: async token=>{assert.equal(token,'signed-token');return {uid:'alice'}},
    verifyAppCheck: async token=>{assert.equal(token,'verified-app')},
    getUser:async()=>({disabled:false,emailVerified:true,customClaims:{existing:'kept'}}),
    setCustomClaims:async(uid,claims)=>writes.push({uid,claims}),...changes
  };
  const request = new Request('https://example.test/bootstrap',{method:'POST',headers:{authorization:'Bearer signed-token','x-firebase-appcheck':'verified-app'},body:JSON.stringify({uid:'attacker',role:'service_role'})});
  return {handler:bootstrapHandler(deps),request,writes};
}
test('bootstrap uses verified UID and only grants authenticated, preserving prior claims',async()=>{
  const f=fixture(); assert.equal((await f.handler(f.request)).status,200);
  assert.deepEqual(f.writes,[{uid:'alice',claims:{existing:'kept',role:'authenticated'}}]);
});
test('bootstrap rejects missing/invalid JWT or App Check and unverified/disabled users',async()=>{
  const f=fixture(); assert.equal((await f.handler(new Request('https://example.test',{method:'POST'}))).status,401);
  for(const changes of [
    {verifyIdToken:async()=>{throw Error('revoked')}},
    {verifyAppCheck:async()=>{throw Error('invalid app')}},
  ]) {const f=fixture(changes);assert.equal((await f.handler(f.request)).status,401);assert.equal(f.writes.length,0)}
  for(const user of [{disabled:true,emailVerified:true},{disabled:false,emailVerified:false},{disabled:false,emailVerified:true,customClaims:{role:'service_role'}}]) {
    const f=fixture({getUser:async()=>user});assert.equal((await f.handler(f.request)).status,403);assert.equal(f.writes.length,0);
  }
});
test('bootstrap is idempotent and does not leak backend failures',async()=>{
  const f=fixture({getUser:async()=>({disabled:false,emailVerified:true,customClaims:{role:'authenticated'}})});
  assert.equal((await f.handler(f.request)).status,200);assert.equal(f.writes.length,0);
  const unavailable=fixture({getUser:async()=>{throw Error('secret detail')}});
  const response=await unavailable.handler(unavailable.request);
  assert.equal(response.status,503);assert.equal((await response.text()).includes('secret detail'),false);
});
test('direct APK enrollment still requires valid JWT and verified account without Play Integrity',async()=>{
 const deps={verifyIdToken:async t=>{if(t!=='valid') throw Error('bad token');return {uid:'reader'}},
 verifyAppCheck:async()=>{throw Error('must not be called')},getUser:async()=>({disabled:false,emailVerified:true}),setCustomClaims:async()=>{}};
 const handler=bootstrapHandler(deps,false);
 for(const token of [null,'bad','valid']) {
   const headers=token?{authorization:'Bearer '+token}:{};
   assert.equal((await handler(new Request('https://example.test',{method:'POST',headers}))).status,token==='valid'?200:401);
 }
 const denied=bootstrapHandler({...deps,getUser:async()=>({disabled:false,emailVerified:false})},false);
 assert.equal((await denied(new Request('https://example.test',{method:'POST',headers:{authorization:'Bearer valid'}}))).status,403);
});
