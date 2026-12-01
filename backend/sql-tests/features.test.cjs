const {test, before, after} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {PGlite} = require('@electric-sql/pglite');
let db;
before(async () => {
 db = new PGlite();
 await db.exec(`create role anon; create role authenticated; create schema auth;
 create function auth.jwt() returns jsonb language sql stable as $$ select coalesce(nullif(current_setting('request.jwt.claims',true),''),'{}')::jsonb $$;
 grant usage on schema public,auth to authenticated,anon;
 create schema storage; create table storage.buckets(id text primary key,name text,public boolean,file_size_limit bigint,allowed_mime_types text[]);
 create table storage.objects(id uuid primary key default gen_random_uuid(),bucket_id text,name text);
 alter table storage.objects enable row level security; grant usage on schema storage to authenticated;
 grant select,insert on storage.objects to authenticated;
 create publication supabase_realtime;`);
 for (const name of ['202611090001_library_foundation.sql','202611220001_library_demo_features.sql','202611230002_showcase_features.sql','202611250001_library_learning_media.sql','202612010001_extra_book_categories.sql'])
   await db.exec(fs.readFileSync('../../supabase/migrations/'+name,'utf8'));
});
after(async()=>db?.close());
async function user(uid, fn, verified=true) {
 await db.exec('begin');
 try {
 await db.query(`select set_config('request.jwt.claims',$1,true)`,[JSON.stringify({sub:uid,role:'authenticated',email_verified:verified,iss:'https://securetoken.google.com/modern-digital-library',aud:'modern-digital-library',auth_time:2000000000})]);
 await db.exec('set local role authenticated'); const result=await fn(); await db.exec('commit'); return result;
 } catch(e) {await db.exec('rollback');throw e;}
}
const rpc=(name,args=[])=>db.query(`select public.${name}(${args.map((_,i)=>'$'+(i+1)).join(',')}) as result`,args);
test('real migration enforces storage ownership, published pagination, comment parent and counts',async()=>{
 for(const uid of ['alice','bob']) { await user(uid,()=>rpc('library_initialize_account')); await user(uid,()=>rpc('library_claim_username',[uid+'_reader'])); }
 await assert.rejects(user('alice',()=>db.query(`insert into storage.objects(bucket_id,name) values('library-files','bob/fake.pdf')`)),{code:'42501'});
 await user('alice',()=>db.query(`insert into storage.objects(bucket_id,name) values('library-files','alice/book.pdf')`));
 await assert.rejects(user('bob',()=>rpc('library_publish_book',['Stolen','X','General','','alice/book.pdf',null])),{code:'42501'});
 const ids=[];
 for(let i=0;i<5;i++) ids.push((await user('alice',()=>rpc('library_publish_book',['Book '+i,'Author','Science','Description','alice/book.pdf',null]))).rows[0].result);
 await assert.rejects(user('alice',()=>rpc('library_publish_book',['Too fast','Author','Science','','alice/book.pdf',null])),{code:'P0001'});
 for(let i=5;i<7;i++) ids.push((await db.query("insert into library_books(title,author,category,status) values($1,'Author','Science','published') returning id",['Book '+i])).rows[0].id);
 const first=(await user('bob',()=>rpc('library_list_books',[0,'Science','']))).rows[0].result;
 const second=(await user('bob',()=>rpc('library_list_books',[1,'Science','']))).rows[0].result;
 assert.equal(first.total,7); assert.equal(first.items.length,6); assert.equal(second.items.length,1);
 assert.equal(new Set([...first.items,...second.items].map(x=>x.id)).size,7);
 assert.equal((await user('bob',()=>rpc('library_list_books',[0,'History','']))).rows[0].result.total,0);
 const comment=(await user('bob',()=>rpc('library_add_comment',[ids[0],'Hello',null]))).rows[0].result;
 await user('alice',()=>rpc('library_add_comment',[ids[0],'Reply',comment]));
 await assert.rejects(user('alice',()=>rpc('library_add_comment',[ids[1],'Wrong book',comment])),{code:'22023'});
 assert.equal((await user('bob',()=>db.query('select * from library_comments'))).rows.length,2);
 await assert.rejects(user('bob',()=>db.exec('delete from library_comments')),{code:'42501'});
 await assert.rejects(user('unverified',()=>rpc('library_list_books',[0,null,'']),false),{code:'42501'});
 await user('bob',()=>rpc('library_set_book_reaction',[ids[0],1]));
 assert.equal((await user('alice',()=>db.query('select likes from library_books where id=$1',[ids[0]]))).rows[0].likes,1);
});

test('ratings are idempotent, plans stay private, reports are scoped and AI is rate limited',async()=>{
 const book=(await db.query("select id from library_books where status='published' limit 1")).rows[0].id;
 await user('alice',()=>rpc('library_rate_book',[book,5]));
 await user('alice',()=>rpc('library_rate_book',[book,5]));
 await user('bob',()=>rpc('library_rate_book',[book,3]));
 assert.deepEqual((await user('alice',()=>rpc('library_rate_book',[book,2]))).rows[0].result,{sum:5,count:2});
 await assert.rejects(user('bob',()=>rpc('library_rate_book',[book,6])),{code:'22023'});
 await user('alice',()=>rpc('library_save_reading_plan',[book,'2030-01-01',true]));
 assert.equal((await user('bob',()=>db.query('select * from library_reading_plans'))).rows.length,0);
 const summary=(await user('alice',()=>rpc('library_reading_summary'))).rows[0].result;
 assert.equal(summary.completed,1);assert.equal(summary.ratings,1);assert.equal(summary.books,7);
 assert.equal((await user('alice',()=>db.query('select * from library_media'))).rows.length,6);
 for(let i=0;i<3;i++)await user('alice',()=>rpc('library_ai_quota'));
 await assert.rejects(user('alice',()=>rpc('library_ai_quota')),{code:'P0001'});
});

test('library media migration is idempotent, relevant, verified-read and admin-write only',async()=>{
 await db.exec(fs.readFileSync('../../supabase/migrations/202611250001_library_learning_media.sql','utf8'));
 const rows=(await user('alice',()=>db.query('select * from library_media'))).rows;
 assert.equal(rows.length,6);assert.equal(rows.filter(r=>r.kind==='video').length,3);
 assert.ok(rows.every(r=>r.source_url.includes('/library-learning-media/v1/')));
 assert.equal((await user('alice',()=>db.query('select * from library_media'),false)).rows.length,0);
 await assert.rejects(user('alice',()=>db.query("insert into library_media(title,kind,source_url,credit) values('forged','audio','https://example.invalid/a.mp3','test')")));
});

test('four new book categories publish and filter, unknown categories remain denied',async()=>{
 await user('categorytester',()=>rpc('library_initialize_account'));
 await user('categorytester',()=>rpc('library_claim_username',['category_tester']));
 for(const category of ['Islamic','Grammar','Health','Education']){
  const name='categorytester/'+category.toLowerCase()+'.pdf';
  await db.query("insert into storage.objects(bucket_id,name) values('library-files',$1)",[name]);
  const id=(await user('categorytester',()=>rpc('library_publish_book',['Test '+category,'Author',category,'Category test',name,null]))).rows[0].result;
  const page=(await user('categorytester',()=>rpc('library_list_books',[0,category,'']))).rows[0].result;
  assert.ok(page.items.some(b=>b.id===id));assert.ok(page.items.every(b=>b.category===category));
 }
 await assert.rejects(user('categorytester',()=>rpc('library_publish_book',['Unknown','Author','Unknown','test','categorytester/islamic.pdf',null])));
});
