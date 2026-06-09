import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gb_foodhub/features/orders/data/supabase_order_repository.dart';
import 'package:gb_foodhub/features/orders/domain/order_repository.dart';
import 'package:gb_foodhub/services/supabase_service.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return SupabaseOrderRepository(ref.watch(supabaseClientProvider));
});

