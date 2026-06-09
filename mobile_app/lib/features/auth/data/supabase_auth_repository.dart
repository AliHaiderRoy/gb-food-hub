import 'package:gb_foodhub/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> signUp({required String email, required String password, required String fullName, required String phone}) async {
    final result = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone},
    );
    final user = result.user;
    if (user == null) return;
    await _client.from('profiles').insert({
      'id': user.id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'role': 'customer',
    });
  }

  @override
  Future<void> sendPasswordReset(String email) => _client.auth.resetPasswordForEmail(email);

  @override
  Future<void> signOut() => _client.auth.signOut();
}

