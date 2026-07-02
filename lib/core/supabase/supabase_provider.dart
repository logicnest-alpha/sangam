import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseProvider = Provider<SupabaseClient?>((ref) {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) {
    return Stream.value(null);
  }

  Stream<User?> authStateStream() async* {
    yield client.auth.currentUser;
    await for (final event in client.auth.onAuthStateChange) {
      yield event.session?.user;
    }
  }

  return authStateStream();
});
