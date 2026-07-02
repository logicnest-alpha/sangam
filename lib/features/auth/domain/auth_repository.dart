import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(Supabase.instance.client);
});

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  Future<void> signInWithEmail(String email, String password) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUpWithEmail(String email, String password) async {
    await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> updateProfile(String fullName) async {
    if (fullName.isEmpty) {
      throw AuthException('Name cannot be empty.');
    }

    await _client.auth.updateUser(
      UserAttributes(data: {'full_name': fullName}),
    );
  }

  Future<void> signOut() {
    return _client.auth.signOut();
  }
}
