import { cert, initializeApp } from 'npm:firebase-admin@14.5.0/app';
import { getAuth } from 'npm:firebase-admin@14.5.0/auth';
import { getAppCheck } from 'npm:firebase-admin@14.5.0/app-check';
import { bootstrapHandler } from '../_shared/bootstrap.ts';

// Never read credentials from the request or bundle them into the Android app.
const credentials = JSON.parse(Deno.env.get('FIREBASE_SERVICE_ACCOUNT_JSON') ?? '{}');
if (credentials.project_id !== 'modern-digital-library') {
  throw new Error('Firebase server credentials missing or for the wrong project.');
}
const app = initializeApp({ credential: cert(credentials), projectId:credentials.project_id });
const auth = getAuth(app);
Deno.serve(bootstrapHandler({
  verifyIdToken: token => auth.verifyIdToken(token, true),
  verifyAppCheck: token => getAppCheck(app).verifyToken(token),
  getUser: uid => auth.getUser(uid),
  setCustomClaims: (uid, claims) => auth.setCustomUserClaims(uid, claims),
}));
