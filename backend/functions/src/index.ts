import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { CallableRequest, HttpsError, onCall } from 'firebase-functions/v2/https';
import { setGlobalOptions } from 'firebase-functions/v2';
import { LibraryService } from './service';

initializeApp();
setGlobalOptions({ region: 'asia-south1', maxInstances: 5 });
const db = getFirestore();
const service = new LibraryService(db);
// The Firebase CLI sets this flag only for local emulators; cloud stays enforced.
const options = { enforceAppCheck: process.env.FUNCTIONS_EMULATOR !== 'true' };

async function verifiedUser(request: CallableRequest) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  const header = request.rawRequest.headers.authorization;
  if (!header?.startsWith('Bearer ')) throw new HttpsError('unauthenticated', 'Session required.');
  let decoded;
  try { decoded = await getAuth().verifyIdToken(header.slice(7), true); }
  catch { throw new HttpsError('unauthenticated', 'Session expired or revoked.'); }
  const user = await getAuth().getUser(decoded.uid);
  if (user.disabled || !user.emailVerified) {
    throw new HttpsError('permission-denied', 'Complete account verification first.');
  }
  const access = await db.doc(`accountAccess/${user.uid}`).get();
  if (!access.exists || access.get('disabled') !== false || decoded.auth_time <= access.get('revokeBefore')) {
    throw new HttpsError('permission-denied', 'Account session is not active.');
  }
  return user.uid;
}

export const initializeAccount = onCall(options, async request => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  const header = request.rawRequest.headers.authorization;
  if (!header?.startsWith('Bearer ')) throw new HttpsError('unauthenticated', 'Session required.');
  try { await getAuth().verifyIdToken(header.slice(7), true); }
  catch { throw new HttpsError('unauthenticated', 'Invalid session.'); }
  const user = await getAuth().getUser(request.auth.uid);
  if (user.disabled || !user.emailVerified) throw new HttpsError('permission-denied', 'Verify your email first.');
  const ref = db.doc(`accountAccess/${user.uid}`);
  await db.runTransaction(async tx => {
    if (!(await tx.get(ref)).exists) tx.create(ref, { disabled: false, revokeBefore: 0 });
  });
  return { initialized: true };
});

export const checkUsername = onCall(options, async request => {
  const uid = await verifiedUser(request);
  await service.rateLimit(uid, 'availability', 60);
  return service.availability(request.data?.username);
});

export const claimUsername = onCall(options, async request => {
  const uid = await verifiedUser(request);
  await service.rateLimit(uid, 'claim', 10);
  return service.claimUsername(uid, request.data?.username);
});

export const setBookReaction = onCall(options, async request => {
  const uid = await verifiedUser(request);
  await service.rateLimit(uid, 'reaction', 30);
  return service.setBookReaction(uid, request.data?.bookId, request.data?.value);
});

export const logoutAllDevices = onCall(options, async request => {
  const uid = await verifiedUser(request);
  // A rules-visible cutoff closes direct reads as well as server endpoints.
  const ref = db.doc(`accountAccess/${uid}`);
  const cutoff = Math.floor(Date.now() / 1000);
  await db.runTransaction(async tx => {
    const current = await tx.get(ref);
    tx.update(ref, { revokeBefore: Math.max(current.get('revokeBefore') ?? 0, cutoff) });
  });
  await getAuth().revokeRefreshTokens(uid);
  return { signedOut: true };
});
