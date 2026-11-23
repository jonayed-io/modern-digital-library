import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'supabase_data.dart';

const useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');
const emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

Future<void> initializeBackend() async {
  if (useEmulators && kReleaseMode) {
    throw StateError('Release builds cannot use emulator authentication.');
  }
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  if (!useEmulators &&
      [projectId, appId, apiKey, senderId].any((s) => s.isEmpty)) {
    throw StateError('Firebase সংযোগ এখনো সেট করা হয়নি।');
  }
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: useEmulators ? 'demo-api-key' : apiKey,
      appId: useEmulators ? '1:1234567890:android:0000000000000000' : appId,
      messagingSenderId: useEmulators ? '1234567890' : senderId,
      projectId: useEmulators ? 'demo-modern-library' : projectId,
    ),
  );
  // Set persistence before routing, so the emulator host is preserved.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  if (useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
    FirebaseFunctions.instanceFor(
      region: 'asia-south1',
    ).useFunctionsEmulator(emulatorHost, 5001);
  } else {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidPlayIntegrityProvider(),
    );
    await initializeLibraryData();
  }
}

class LibraryBackend {
  final auth = FirebaseAuth.instance;
  final functions = FirebaseFunctions.instanceFor(region: 'asia-south1');
  LibraryData? get data => useEmulators ? null : LibraryData();

  Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register(String email, String password) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await result.user!.sendEmailVerification();
  }

  Future<void> refreshVerification() async {
    await auth.currentUser!.reload();
    await auth.currentUser!.getIdToken(true);
    if (auth.currentUser!.emailVerified) {
      if (useEmulators) {
        await functions.httpsCallable('initializeAccount').call();
      } else {
        await data!.initializeAccount();
      }
    }
  }

  Future<bool> usernameAvailable(String name) async {
    if (!useEmulators) return data!.usernameAvailable(name);
    final result = await functions.httpsCallable('checkUsername').call({
      'username': name,
    });
    return (result.data as Map)['available'] == true;
  }

  Future<void> claimUsername(String name) async {
    if (!useEmulators) return data!.claimUsername(name);
    await functions.httpsCallable('claimUsername').call({'username': name});
  }

  Future<void> logout() async {
    // Always end the Firebase session even if closing a socket fails.
    try {
      await data?.clearRealtime();
    } finally {
      await auth.signOut();
    }
  }

  Future<void> logoutAllDevices() async {
    if (useEmulators) {
      await functions.httpsCallable('logoutAllDevices').call();
    } else {
      await data!.logoutAllDevices();
    }
    await logout();
  }
}
