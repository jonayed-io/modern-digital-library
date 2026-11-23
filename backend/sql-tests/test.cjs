const {test,before,after} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {PGlite} = require('@electric-sql/pglite');
let db;
const book='00000000-0000-4000-8000-000000000001';
const draft='00000000-0000-4000-8000-000000000002';
before(async()=>{
  db = new PGlite();
  // Only Supabase's JWT helper/roles are simulated. Migration/RLS/SQL execute in PG.
  await db.exec(`create role anon; create role authenticated; create schema auth;
    create function auth.jwt() returns jsonb language sql stable as
    $$ select coalesce(nullif(current_setting('request.jwt.claims',true),''),'{}')::jsonb $$;
    grant usage on schema public, auth to authenticated, anon;
    grant execute on function auth.jwt() to authenticated, anon;`);
  await db.exec(fs.readFileSync('../../supabase/migrations/202611090001_library_foundation.sql','utf8'));
  await db.query(`insert into public.library_books(id,title,status) values($1,'Public book','published'),($2,'Draft','draft')`,[book,draft]);
});
after(async()=>{await db?.close()});
async function asUser(uid, fn, overrides={}) {
  await db.exec('begin');
  try {
    await db.query(`select set_config('request.jwt.claims',$1,true)`,[JSON.stringify({sub:uid,iss:'https://securetoken.google.com/modern-digital-library',aud:'modern-digital-library',role:'authenticated',email_verified:true,auth_time:100,...overrides})]);
    await db.exec('set local role authenticated');
    const result=await fn();
    await db.exec('commit'); return result;
  } catch(e){await db.exec('rollback');throw e}
}
const rpc=(name,args=[])=>db.query(`select public.${name}(${args.map((_,i)=>'$'+(i+1)).join(',')}) as result`,args);

test('only verified Firebase identities initialize; disabled account cannot reset itself',async()=>{
  for(const overrides of [{email_verified:false},{iss:'https://other.test'},{aud:'other'},{role:'anon'}]) {
    await assert.rejects(asUser('invalid',()=>rpc('library_initialize_account'),overrides),{code:'42501'});
  }
  for(const uid of ['alice','bob']) await asUser(uid,()=>rpc('library_initialize_account'));
  await db.query(`update library_private.account_access set disabled=true where uid='alice'`);
  await assert.rejects(asUser('alice',()=>rpc('library_initialize_account')),{code:'42501'});
  await db.query(`update library_private.account_access set disabled=false where uid='alice'`);
});
test('username normalization, uniqueness, immutable claim and reserved names',async()=>{
  await asUser('alice',()=>rpc('library_claim_username',[' Reader_01 ']));
  assert.equal((await asUser('bob',()=>rpc('library_username_available',['READER_01']))).rows[0].result,false);
  await assert.rejects(asUser('bob',()=>rpc('library_claim_username',['reader_01'])),{code:'23505'});
  await asUser('alice',()=>rpc('library_claim_username',['reader_01']));
  await assert.rejects(asUser('alice',()=>rpc('library_claim_username',['renamed'])),{code:'22023'});
  for(const name of ['admin','../user','ab',null]) await assert.rejects(asUser('bob',()=>rpc('library_claim_username',[name])),{code:'22023'});
});
test('reaction retry/switch/removal keeps totals and no phone identity is needed',async()=>{
  const call=(uid,value)=>asUser(uid,()=>rpc('library_set_book_reaction',[book,value]));
  await call('alice',1); await call('alice',1); await call('bob',-1);
  assert.deepEqual((await call('alice',-1)).rows[0].result,{value:-1,likes:0,dislikes:2});
  assert.deepEqual((await call('bob',0)).rows[0].result,{value:0,likes:0,dislikes:1});
  await assert.rejects(asUser('alice',()=>rpc('library_set_book_reaction',[draft,1])),{code:'P0002'});
  await assert.rejects(call('alice',2),{code:'22023'});
});
test('RLS hides other users notes, drafts and reactions and blocks forged owner',async()=>{
  const note='00000000-0000-4000-8000-000000000003';
  await asUser('alice',()=>db.query('insert into library_notes(id,uid,book_id,body) values($1,$2,$3,$4)',[note,'alice',book,'private note']));
  assert.equal((await asUser('bob',()=>db.query('select * from library_notes'))).rows.length,0);
  assert.equal((await asUser('alice',()=>db.query('select * from library_notes'))).rows.length,1);
  assert.equal((await asUser('bob',()=>db.query('select * from library_books'))).rows.length,1);
  assert.equal((await asUser('bob',()=>db.query('select * from library_reactions'))).rows.length,0);
  await assert.rejects(asUser('bob',()=>db.query('insert into library_notes(uid,book_id,body) values($1,$2,$3)',['alice',book,'forged'])),{code:'42501'});
  await assert.rejects(asUser('alice',()=>db.query('update library_notes set uid=$1 where id=$2',['bob',note])),{code:'42501'});
  for(const table of ['library_profiles','library_books','library_reactions']) {
    await assert.rejects(asUser('alice',()=>db.exec(`delete from ${table}`)),{code:'42501'});
  }
  await assert.rejects(asUser('alice',()=>db.exec('select * from library_private.account_access')),{code:'42501'});
});
test('rate limit is server-side, anonymous cannot execute, cutoff denies existing session',async()=>{
  for(let i=0;i<60;i++) {
    try{await asUser('bob',()=>rpc('library_username_available',['available_name']))}catch(e){assert.equal(e.code,'P0001');break}
  }
  await assert.rejects(asUser('bob',()=>rpc('library_username_available',['available_name'])),{code:'P0001'});
  await db.exec('begin; set local role anon');
  try {await assert.rejects(rpc('library_initialize_account'),{code:'42501'})} finally {await db.exec('rollback')}
  await asUser('alice',()=>rpc('library_logout_all'));
  await assert.rejects(asUser('alice',()=>rpc('library_initialize_account')),{code:'42501'});
  assert.equal((await asUser('alice',()=>db.query('select * from library_notes'))).rows.length,0);
});
