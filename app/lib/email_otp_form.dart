import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

class EmailOtpForm extends StatefulWidget {
  const EmailOtpForm({
    super.key,
    required this.send,
    required this.verify,
    this.initialEmail = '',
  });
  final Future<void> Function(String) send;
  final Future<void> Function(String, String) verify;
  final String initialEmail;
  @override
  State<EmailOtpForm> createState() => _EmailOtpFormState();
}

class _EmailOtpFormState extends State<EmailOtpForm> {
  late final TextEditingController email = TextEditingController(
    text: widget.initialEmail,
  );
  final code = TextEditingController();
  Timer? timer;
  String? sentTo;
  String? message;
  bool busy = false;
  int seconds = 0;
  @override
  void dispose() {
    timer?.cancel();
    email.dispose();
    code.dispose();
    super.dispose();
  }

  String errorMessage(Object error) {
    if (error is AuthException) {
      if (error.code == 'otp_expired' || error.code == 'otp_disabled') {
        return 'OTP ভুল অথবা মেয়াদ শেষ। কোড যাচাই করুন বা নতুন OTP নিন।';
      }
      if (error.code == 'over_email_send_rate_limit' ||
          error.code == 'over_request_rate_limit') {
        return 'কিছুক্ষণ অপেক্ষা করে আবার চেষ্টা করুন।';
      }
      if (error.code == 'email_address_not_authorized' ||
          error.code == 'unexpected_failure') {
        return 'OTP পাঠানো যায়নি। ইমেইল পাঠানোর সংযোগ যাচাই করতে হবে।';
      }
    }
    return 'কাজটি হয়নি। ইমেইল, OTP ও ইন্টারনেট সংযোগ যাচাই করে আবার চেষ্টা করুন।';
  }

  Future<void> send() async {
    if (busy || seconds > 0) return;
    final address = email.text.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)) {
      setState(() => message = 'সঠিক ইমেইল ঠিকানা লিখুন।');
      return;
    }
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await widget.send(address);
      if (!mounted) return;
      setState(() {
        sentTo = address;
        seconds = 60;
        code.clear();
        message = 'আপনার ইমেইলে OTP পাঠানো হয়েছে। Inbox ও Spam দেখুন।';
      });
      timer?.cancel();
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() => seconds--);
        if (seconds <= 0) t.cancel();
      });
    } catch (e) {
      if (mounted) setState(() => message = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> verify() async {
    if (busy || sentTo == null) return;
    if (!RegExp(r'^\d{6}$').hasMatch(code.text.trim())) {
      setState(() => message = 'ইমেইলে পাওয়া ৬ সংখ্যার OTP লিখুন।');
      return;
    }
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await widget.verify(sentTo!, code.text.trim());
    } catch (e) {
      if (mounted) setState(() => message = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'ইমেইলে পাওয়া ৬ সংখ্যার OTP দিয়ে প্রবেশ করুন। পাসওয়ার্ড লাগবে না।',
      ),
      const SizedBox(height: 16),
      TextField(
        controller: email,
        enabled: !busy && sentTo == null,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: const InputDecoration(
          labelText: 'ইমেইল',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      if (sentTo == null)
        FilledButton(
          onPressed: busy ? null : send,
          child: const Text('OTP পাঠান'),
        )
      else ...[
        TextField(
          controller: code,
          enabled: !busy,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: '৬ সংখ্যার OTP',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => verify(),
        ),
        FilledButton(
          onPressed: busy ? null : verify,
          child: const Text('OTP যাচাই করে প্রবেশ করুন'),
        ),
        TextButton(
          onPressed: busy || seconds > 0 ? null : send,
          child: Text(
            seconds > 0
                ? 'আবার OTP নিতে $seconds সেকেন্ড অপেক্ষা করুন'
                : 'আবার OTP পাঠান',
          ),
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => setState(() {
                  timer?.cancel();
                  seconds = 0;
                  sentTo = null;
                  code.clear();
                  message = null;
                }),
          child: const Text('ইমেইল পরিবর্তন করুন'),
        ),
      ],
      if (busy) const LinearProgressIndicator(),
      if (message != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(message!, semanticsLabel: message),
        ),
    ],
  );
}
