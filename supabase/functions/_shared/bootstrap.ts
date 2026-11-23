// Pure handler: actual Firebase Admin/App Check verification is injected by index.ts.
export interface BootstrapDependencies {
  verifyIdToken(token: string): Promise<{ uid: string }>;
  verifyAppCheck(token: string): Promise<unknown>;
  getUser(uid: string): Promise<{
    disabled: boolean; emailVerified: boolean;
    customClaims?: Record<string, unknown>;
  }>;
  setCustomClaims(uid: string, claims: Record<string, unknown>): Promise<void>;
}

export function bootstrapHandler(deps: BootstrapDependencies, requireAppCheck = true) {
  return async (request: Request): Promise<Response> => {
    const respond = (status: number, code: string) => new Response(
      JSON.stringify({ code }),
      { status, headers: { 'content-type': 'application/json', 'cache-control': 'no-store' } },
    );
    if (request.method !== 'POST') return respond(405, 'method_not_allowed');
    const authorization = request.headers.get('authorization');
    const appCheck = request.headers.get('x-firebase-appcheck');
    if (!authorization?.startsWith('Bearer ') || (requireAppCheck && !appCheck)) return respond(401,'verification_required');
    let uid: string;
    try {
      if (requireAppCheck) await deps.verifyAppCheck(appCheck!);
      uid = (await deps.verifyIdToken(authorization.slice(7))).uid;
    } catch { return respond(401, 'invalid_session'); }
    try {
      const user = await deps.getUser(uid);
      if (user.disabled || !user.emailVerified) return respond(403, 'verify_email_first');
      if (user.customClaims?.role !== undefined && user.customClaims.role !== 'authenticated') {
        return respond(403, 'unexpected_role');
      }
      if (user.customClaims?.role !== 'authenticated') {
        await deps.setCustomClaims(uid, { ...user.customClaims, role:'authenticated' });
      }
      return respond(200, 'role_ready');
    } catch { return respond(503, 'setup_unavailable'); }
  };
}
