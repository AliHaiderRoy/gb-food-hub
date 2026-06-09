import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gb_foodhub/features/auth/data/supabase_auth_repository.dart';
import 'package:gb_foodhub/features/auth/domain/auth_repository.dart';
import 'package:gb_foodhub/services/supabase_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

