// Supabase verifies and consumes the emailed OTP. This bridge preserves Firebase
// UIDs so existing usernames, books, reactions and storage paths keep working.
export interface EmailOtpDependencies {
  verifyEmailSession(token: string): Promise<{ email: string; confirmed: boolean; anonymous: boolean }>;
  findFirebaseUser(email: string): Promise<{ uid: string; disabled: boolean } | null>;
  createFirebaseUser(email: string): Promise<{ uid: string; disabled: boolean }>;
  markEmailVerified(uid: string): Promise<void>;
  createFirebaseToken(uid: string): Promise<string>;
}

export function emailOtpSessionHandler(deps: EmailOtpDependencies) {
  return async (request: Request): Promise<Response> => {
    const respond = (status: number, body: Record<string, unknown>) => new Response(
      JSON.stringify(body), { status, headers: {
        'content-type': 'application/json', 'cache-control': 'no-store',
      } },
    );
    if (request.method !== 'POST') return respond(405, { code: 'method_not_allowed' });
    const authorization = request.headers.get('authorization');
    if (!authorization?.startsWith('Bearer ') || authorization.length > 16000) {
      return respond(401, { code: 'email_otp_required' });
    }
    let email: string;
    try {
      const session = await deps.verifyEmailSession(authorization.slice(7));
      email = session.email.trim().toLowerCase();
      if (!session.confirmed || session.anonymous || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        return respond(403, { code: 'verify_email_first' });
      }
    } catch { return respond(401, { code: 'invalid_email_session' }); }
    try {
      let user = await deps.findFirebaseUser(email);
      if (!user) {
        try { user = await deps.createFirebaseUser(email); }
        catch {
          // A concurrent verification can create the same account first.
          user = await deps.findFirebaseUser(email);
          if (!user) throw new Error('Account setup failed');
        }
      }
      if (user.disabled) return respond(403, { code: 'account_disabled' });
      await deps.markEmailVerified(user.uid);
      const token = await deps.createFirebaseToken(user.uid);
      return respond(200, { customToken: token });
    } catch { return respond(503, { code: 'account_setup_unavailable' }); }
  };
}
