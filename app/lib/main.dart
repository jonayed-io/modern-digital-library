import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

import 'core/backend.dart';
import 'library_screen.dart';
import 'core/email_otp.dart';
import 'email_otp_form.dart';
import 'core/design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? setupError;
  try {
    await initializeBackend();
  } catch (_) {
    setupError =
        'Firebase সংযোগ প্রস্তুত নয়। Cloud setup সম্পন্ন হলে লগইন চালু হবে।';
  }
  runApp(LibraryApp(setupError: setupError));
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key, this.setupError});
  final String? setupError;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Modern Digital Library',
    debugShowCheckedModeBanner: false,
    theme: LibraryDesign.theme(),
    themeMode: ThemeMode.light,
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff246859),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: setupError != null
        ? Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 64),
                    const SizedBox(height: 24),
                    const Text(
                      'Modern Digital Library',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(setupError!, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          )
        : const AccountScreen(),
  );
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final backend = LibraryBackend();
  final otpLogin = EmailOtpLogin();
  final username = TextEditingController();
  StreamSubscription<User?>? subscription;
  Timer? debounce;
  bool busy = false;
  bool? available;
  int lookupVersion = 0;
  String? message;
  String? claimedUsername;

  @override
  void initState() {
    super.initState();
    subscription = backend.auth.userChanges().listen((_) {
      ++lookupVersion;
      debounce?.cancel();
      if (mounted) setState(() => available = null);
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    debounce?.cancel();
    unawaited(otpLogin.dispose());
    username.dispose();
    super.dispose();
  }

  Future<void> perform(
    Future<void> Function() action, {
    String? success,
  }) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await action();
      if (mounted) setState(() => message = success);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(
          () => message =
              'কাজটি হয়নি (${e.code})। তথ্য ও ইন্টারনেট সংযোগ পরীক্ষা করুন।',
        );
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        setState(
          () =>
              message = 'অনুরোধটি সম্পন্ন হয়নি (${e.code})। আবার চেষ্টা করুন।',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'সংযোগে সমস্যা হয়েছে। আবার চেষ্টা করুন।');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void checkUsername(String value) {
    debounce?.cancel();
    final version = ++lookupVersion;
    setState(() => available = null);
    if (!RegExp(r'^[a-z0-9_]{3,24}$').hasMatch(value.trim().toLowerCase())) {
      return;
    }
    debounce = Timer(const Duration(milliseconds: 450), () async {
      try {
        final result = await backend.usernameAvailable(value);
        if (mounted && version == lookupVersion) {
          setState(() => available = result);
        }
      } catch (_) {
        if (mounted && version == lookupVersion) {
          setState(() => available = null);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = backend.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Modern Digital Library')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const ReadingHero(
                title: 'আপনার বইয়ের\nনিজস্ব ঠিকানা।',
                subtitle: 'পড়ুন, শিখুন, সবার সঙ্গে আলোচনা করুন।',
              ),
              const SizedBox(height: 24),
              Text(
                user == null ? 'ইমেইল দিয়ে প্রবেশ করুন' : 'আপনার অ্যাকাউন্ট',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              if (user == null || !user.emailVerified) ...[
                EmailOtpForm(
                  key: ValueKey(user?.uid ?? 'signed-out'),
                  initialEmail: user?.email ?? '',
                  send: otpLogin.send,
                  verify: otpLogin.verify,
                ),
              ] else ...[
                Text(user.email ?? ''),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.local_library),
                  label: const Text('লাইব্রেরি খুলুন'),
                  onPressed: busy
                      ? null
                      : () => perform(() async {
                          await backend.refreshVerification();
                          if (!context.mounted) return;
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LibraryScreen(),
                            ),
                          );
                        }),
                ),
                const SizedBox(height: 16),
                const Text(
                  'প্রথমে অ্যাকাউন্টের সংযোগ যাচাই করুন। এরপর আপনার unique username নির্বাচন করুন।',
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => perform(
                          backend.refreshVerification,
                          success: 'অ্যাকাউন্ট সংযুক্ত হয়েছে।',
                        ),
                  child: const Text('অ্যাকাউন্ট সংযুক্ত করুন'),
                ),
                TextField(
                  controller: username,
                  enabled: !busy && claimedUsername == null,
                  onChanged: checkUsername,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    border: const OutlineInputBorder(),
                    helperText: available == null
                        ? '3–24 অক্ষর: a–z, 0–9, _; সংযোগ না থাকলে availability অজানা'
                        : available!
                        ? 'নামটি এখন খালি আছে'
                        : 'নামটি ইতিমধ্যে ব্যবহৃত',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed:
                      busy || available != true || claimedUsername != null
                      ? null
                      : () => perform(() async {
                          final requested = username.text.trim().toLowerCase();
                          await backend.claimUsername(requested);
                          if (mounted) {
                            setState(() => claimedUsername = requested);
                          }
                        }, success: 'Username সংরক্ষিত হয়েছে।'),
                  child: const Text('Username সংরক্ষণ করুন'),
                ),
                if (claimedUsername != null)
                  Text('আপনার username: $claimedUsername'),
              ],
              if (busy)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: LinearProgressIndicator(),
                ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(message!, semanticsLabel: message),
                ),
              if (user != null)
                TextButton(
                  onPressed: busy
                      ? null
                      : () => perform(() async {
                          ++lookupVersion;
                          debounce?.cancel();
                          await backend.logout();
                          claimedUsername = null;
                          available = null;
                          username.clear();
                        }),
                  child: const Text('লগআউট'),
                ),
              if (user?.emailVerified == true)
                TextButton(
                  onPressed: busy
                      ? null
                      : () => perform(() async {
                          ++lookupVersion;
                          debounce?.cancel();
                          await backend.logoutAllDevices();
                          claimedUsername = null;
                          available = null;
                          username.clear();
                        }),
                  child: const Text('সব ডিভাইস থেকে লগআউট'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
