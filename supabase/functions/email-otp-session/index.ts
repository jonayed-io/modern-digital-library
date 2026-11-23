import { cert, initializeApp } from 'npm:firebase-admin@14.5.0/app';
import { getAuth } from 'npm:firebase-admin@14.5.0/auth';
import { emailOtpSessionHandler } from '../_shared/email-otp-session.ts';

const credentials = JSON.parse(Deno.env.get('FIREBASE_SERVICE_ACCOUNT_JSON') ?? '{}');
if (credentials.project_id !== 'modern-digital-library') throw new Error('Wrong server configuration');
const app = initializeApp({ credential: cert(credentials), projectId: credentials.project_id });
const auth = getAuth(app);
const projectUrl = 'https://wifoldjrgtltiibdsasr.supabase.co';
const key = Deno.env.get('SUPABASE_ANON_KEY');
if (!key) throw new Error('Missing server auth configuration');

Deno.serve(emailOtpSessionHandler({
  verifyEmailSession: async token => {
    // Never accept a Firebase JWT or a token from another Supabase project.
    const part = token.split('.')[1];
    const claims = JSON.parse(atob(part.replace(/-/g, '+').replace(/_/g, '/')));
    if (claims.iss !== projectUrl + '/auth/v1' || claims.aud !== 'authenticated') throw new Error('Wrong issuer');
    const response = await fetch(projectUrl + '/auth/v1/user', {
      headers: { apikey: key, authorization: 'Bearer ' + token },
      signal: AbortSignal.timeout(10000),
    });
    if (!response.ok) throw new Error('Invalid session');
    const user = await response.json();
    if (!user.id || user.id !== claims.sub) throw new Error('Wrong subject');
    return { email: user.email ?? '', confirmed: !!user.email_confirmed_at, anonymous: user.is_anonymous === true };
  },
  findFirebaseUser: async email => {
    try { return await auth.getUserByEmail(email); }
    catch (e) {
      if ((e as { code?: string }).code === 'auth/user-not-found') return null;
      throw e;
    }
  },
  createFirebaseUser: email => auth.createUser({ email, emailVerified: true }),
  markEmailVerified: async uid => { await auth.updateUser(uid, { emailVerified: true }); },
  createFirebaseToken: uid => auth.createCustomToken(uid),
}));
