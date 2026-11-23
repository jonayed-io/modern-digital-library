import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modern_digital_library/email_otp_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

void main() {
  testWidgets(
    'OTP flow validates email and code and binds verification to sent address',
    (tester) async {
      String? requested;
      List<String>? verified;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmailOtpForm(
              send: (email) async {
                requested = email;
              },
              verify: (email, code) async {
                verified = [email, code];
              },
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).first, 'not-email');
      await tester.tap(find.text('OTP পাঠান'));
      await tester.pump();
      expect(requested, isNull);
      await tester.enterText(
        find.byType(TextField).first,
        ' Reader@Example.com ',
      );
      await tester.tap(find.text('OTP পাঠান'));
      await tester.pump();
      expect(requested, 'reader@example.com');
      expect(find.text('৬ সংখ্যার OTP'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '123');
      await tester.tap(find.text('OTP যাচাই করে প্রবেশ করুন'));
      await tester.pump();
      expect(verified, isNull);
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('OTP যাচাই করে প্রবেশ করুন'));
      await tester.pump();
      expect(verified, ['reader@example.com', '123456']);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('failed delivery is honest and expired code stays on the form', (
    tester,
  ) async {
    bool failSend = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmailOtpForm(
            send: (_) async {
              if (failSend) throw const AuthException('Delivery unavailable');
            },
            verify: (_, _) async {
              throw const AuthException('expired', code: 'otp_expired');
            },
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'reader@example.com');
    await tester.tap(find.text('OTP পাঠান'));
    await tester.pump();
    expect(find.text('৬ সংখ্যার OTP'), findsNothing);
    failSend = false;
    await tester.tap(find.text('OTP পাঠান'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('OTP যাচাই করে প্রবেশ করুন'));
    await tester.pump();
    expect(find.textContaining('OTP ভুল অথবা মেয়াদ শেষ'), findsOneWidget);
    await tester.tap(find.text('ইমেইল পরিবর্তন করুন'));
    await tester.pump();
    expect(find.text('OTP পাঠান'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
