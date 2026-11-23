import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> initializeLibraryData() async {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (url.isEmpty || !key.startsWith('sb_publishable_')) {
    throw StateError('Supabase client configuration is missing.');
  }
  await Supabase.initialize(
    url: url,
    publishableKey: key,
    // Firebase remains the only login authority. Never embed service-role keys.
    accessToken: () async => FirebaseAuth.instance.currentUser?.getIdToken(),
    debug: false,
  );
}

class LibraryData {
  final client = Supabase.instance.client;

  Future<void> initializeAccount() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser!;
    final token = await user.getIdTokenResult(true);
    if (token.claims?['role'] != 'authenticated') {
      final result = await client.functions.invoke('enroll-account');
      if (result.status != 200) throw StateError('Account setup failed.');
      await user.getIdToken(true);
    }
    await client.rpc('library_initialize_account');
  }

  Future<bool> usernameAvailable(String name) async =>
      await client.rpc(
            'library_username_available',
            params: {'p_username': name},
          )
          as bool;

  Future<void> claimUsername(String name) async {
    await client.rpc('library_claim_username', params: {'p_username': name});
  }

  Future<void> logoutAllDevices() async {
    await client.rpc('library_logout_all');
  }

  Future<void> clearRealtime() async {
    await client.removeAllChannels();
  }

  Future<Map<String, dynamic>> books(
    int page,
    String? category,
    String search,
  ) async => Map<String, dynamic>.from(
    await client.rpc(
      'library_list_books',
      params: {
        'p_page': page,
        'p_category': category,
        'p_search': search.trim(),
      },
    ),
  );

  Future<Map<String, dynamic>?> profile() async => client
      .from('library_profiles')
      .select()
      .eq('uid', FirebaseAuth.instance.currentUser!.uid)
      .maybeSingle();

  Stream<List<Map<String, dynamic>>> bookStream(String id) =>
      client.from('library_books').stream(primaryKey: ['id']).eq('id', id);

  Stream<List<Map<String, dynamic>>> comments(String id) => client
      .from('library_comments')
      .stream(primaryKey: ['id'])
      .eq('book_id', id)
      .order('created_at');

  Future<void> comment(String id, String body, String? parent) async {
    await client.rpc(
      'library_add_comment',
      params: {'p_book_id': id, 'p_body': body, 'p_parent_id': parent},
    );
  }

  Future<int> reaction(String id) async {
    final row = await client
        .from('library_reactions')
        .select('value')
        .eq('book_id', id)
        .eq('uid', FirebaseAuth.instance.currentUser!.uid)
        .maybeSingle();
    return row?['value'] as int? ?? 0;
  }

  Future<void> react(String id, int value) async {
    await client.rpc(
      'library_set_book_reaction',
      params: {'p_book_id': id, 'p_value': value},
    );
  }

  Future<String> signedUrl(String bucket, String path) =>
      client.storage.from(bucket).createSignedUrl(path, 300);

  Future<void> rate(String bookId, int stars) async {
    await client.rpc(
      'library_rate_book',
      params: {'p_book_id': bookId, 'p_stars': stars},
    );
  }

  Future<int> myRating(String bookId) async {
    final row = await client
        .from('library_ratings')
        .select('stars')
        .eq('book_id', bookId)
        .eq('uid', FirebaseAuth.instance.currentUser!.uid)
        .maybeSingle();
    return row?['stars'] as int? ?? 0;
  }

  Future<Map<String, dynamic>> summary() async =>
      Map<String, dynamic>.from(await client.rpc('library_reading_summary'));
  Future<List<Map<String, dynamic>>> media() async =>
      await client.from('library_media').select().order('title');
  Future<List<Map<String, dynamic>>> plans() async => await client
      .from('library_reading_plans')
      .select('*,library_books(title)')
      .order('target_date');
  Future<Map<String, dynamic>?> plan(String bookId) async => client
      .from('library_reading_plans')
      .select()
      .eq('book_id', bookId)
      .maybeSingle();
  Future<void> savePlan(String bookId, DateTime date, bool completed) async {
    await client.rpc(
      'library_save_reading_plan',
      params: {
        'p_book_id': bookId,
        'p_target_date': date.toIso8601String().split('T').first,
        'p_completed': completed,
      },
    );
  }
}
