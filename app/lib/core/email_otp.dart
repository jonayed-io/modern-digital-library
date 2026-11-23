import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EmailOtpLogin {
  // A separate, memory-only Auth client. The library's main Supabase client
  // continues to use Firebase JWTs and must not be replaced with this session.
  final SupabaseClient client = SupabaseClient(
    const String.fromEnvironment('SUPABASE_URL'),
    const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    // Numeric email OTP is verified directly, without a redirect/PKCE exchange.
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );

  Future<void> send(String email) => client.auth.signInWithOtp(
    email: email.trim().toLowerCase(),
    shouldCreateUser: true,
  );

  Future<void> verify(String email, String code) async {
    final response = await client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: code.trim(),
      type: OtpType.email,
    );
    final session = response.session;
    if (session == null) throw StateError('OTP session missing');
    final result = await client.functions.invoke(
      'email-otp-session',
      headers: {'authorization': 'Bearer ${session.accessToken}'},
    );
    final customToken = (result.data as Map)['customToken'];
    if (result.status != 200 || customToken is! String || customToken.isEmpty) {
      throw StateError('Account setup failed');
    }
    await FirebaseAuth.instance.signInWithCustomToken(customToken);
    // Keep no second-provider refresh session after the bridge has completed.
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
  }

  Future<void> dispose() => client.dispose();
}
