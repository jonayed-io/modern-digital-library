const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, collection, getDocs, query, where } = require('firebase/firestore');
const { initializeApp, deleteApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { LibraryService } = require('../lib/service');

if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error('Use the Firestore emulator; never run against live data.');
const projectId = 'demo-modern-library';
let env, app, db, service;
before(async () => {
  env = await initializeTestEnvironment({projectId, firestore: {rules: fs.readFileSync('../../firebase/firestore.rules','utf8')}});
  app = initializeApp({projectId}, 'integration');
  db = getFirestore(app);
  service = new LibraryService(db);
});
after(async () => { await env?.cleanup(); if (app) await deleteApp(app); });
beforeEach(async () => {
  await env.clearFirestore();
  for (const uid of ['alice', 'bob']) await db.doc(`accountAccess/${uid}`).set({disabled:false, revokeBefore:0});
});
const client = (uid, extra = {}) => env.authenticatedContext(uid, { email_verified:true, auth_time:100, ...extra }).firestore();

test('concurrent username claims have exactly one winner and cannot rename', async () => {
  const results = await Promise.allSettled([service.claimUsername('alice','Reader'), service.claimUsername('bob','reader')]);
  assert.equal(results.filter(r => r.status === 'fulfilled').length,1);
  assert.equal(results.find(r => r.status === 'rejected').reason.code, 'already-exists');
  const winner = (await db.doc('usernames/reader').get()).get('uid');
  await service.claimUsername(winner, 'reader');
  await assert.rejects(service.claimUsername(winner,'other_name'), {code:'failed-precondition'});
  assert.deepEqual(await service.availability('READER'), { username:'reader', available:false });
});
test('concurrent reactions, retries and switching preserve totals', async () => {
  await db.doc('books/book1').set({status:'published', likes:0, dislikes:0});
  await Promise.all(Array.from({length:8},(_,i) => service.setBookReaction(`user${i}`, 'book1',1)));
  await service.setBookReaction('user0','book1',1);
  await service.setBookReaction('user1','book1',-1);
  await service.setBookReaction('user2','book1',0);
  const book = (await db.doc('books/book1').get()).data();
  assert.equal(book.likes,6); assert.equal(book.dislikes,1);
  await assert.rejects(service.setBookReaction('alice','missing',1),{code:'not-found'});
});
test('server rate limit rejects requests after quota', async () => {
  await service.rateLimit('alice','test',2);
  await service.rateLimit('alice','test',2);
  await assert.rejects(service.rateLimit('alice','test',2),{code:'resource-exhausted'});
});
test('private data is owner-only; account state and email verification are enforced', async () => {
  await db.doc('privateUsers/alice').set({email:'private@example.test'});
  await assertSucceeds(getDoc(doc(client('alice'),'privateUsers/alice')));
  await assertFails(getDoc(doc(client('bob'),'privateUsers/alice')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(),'privateUsers/alice')));
  await assertFails(getDoc(doc(client('alice',{email_verified:false}),'privateUsers/alice')));
  await db.doc('accountAccess/alice').update({revokeBefore:100});
  await assertFails(getDoc(doc(client('alice'),'privateUsers/alice')));
  await assertSucceeds(getDoc(doc(client('alice',{auth_time:101}),'privateUsers/alice')));
  await db.doc('accountAccess/alice').update({disabled:true});
  await assertFails(getDoc(doc(client('alice',{auth_time:101}),'privateUsers/alice')));
});
test('clients cannot forge roles, claim usernames or mutate counters', async () => {
  const alice = client('alice');
  for (const path of ['accountAccess/alice','usernames/reader','publicProfiles/alice','books/book1','books/book1/reactions/alice','privateUsers/alice']) {
    await assertFails(setDoc(doc(alice,path),{admin:true,likes:100}));
  }
  await db.doc('usernames/reader').set({uid:'bob'});
  await assertFails(getDoc(doc(alice,'usernames/reader')));
});
test('published catalog allows constrained queries; drafts and unbounded queries denied', async () => {
  await db.doc('books/public').set({status:'published'});
  await db.doc('books/draft').set({status:'draft'});
  const alice = client('alice');
  await assertSucceeds(getDocs(query(collection(alice,'books'),where('status','==','published'))));
  await assertFails(getDocs(collection(alice,'books')));
  await assertFails(getDoc(doc(alice,'books/draft')));
});
