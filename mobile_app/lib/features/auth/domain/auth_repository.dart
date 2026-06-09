abstract interface class AuthRepository {
  Future<void> signIn({required String email, required String password});
  Future<void> signUp({required String email, required String password, required String fullName, required String phone});
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

