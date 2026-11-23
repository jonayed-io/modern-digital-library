import { cert, initializeApp } from 'npm:firebase-admin@14.5.0/app';
import { getAuth } from 'npm:firebase-admin@14.5.0/auth';
import { bootstrapHandler } from '../_shared/bootstrap.ts';

const credentials = JSON.parse(Deno.env.get('FIREBASE_SERVICE_ACCOUNT_JSON') ?? '{}');
if (credentials.project_id !== 'modern-digital-library') throw new Error('Wrong server configuration');
const app = initializeApp({ credential: cert(credentials), projectId: credentials.project_id });
const auth = getAuth(app);
// Direct APK installations authenticate using a verified, non-revoked Firebase
// ID token. Play Integrity is not required for this enrollment endpoint.
// Only the ordinary authenticated role is granted; database RLS still applies.
Deno.serve(bootstrapHandler({
  verifyIdToken: token => auth.verifyIdToken(token, true),
  verifyAppCheck: async () => { throw new Error('Unused for JWT enrollment'); },
  getUser: uid => auth.getUser(uid),
  setCustomClaims: (uid, claims) => auth.setCustomUserClaims(uid, claims),
}, false));
