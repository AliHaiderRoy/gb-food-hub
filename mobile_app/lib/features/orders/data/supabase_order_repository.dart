import 'package:gb_foodhub/features/orders/domain/order_repository.dart';
import 'package:gb_foodhub/shared/models/order.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseOrderRepository implements OrderRepository {
  const SupabaseOrderRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<String> placeCashOnDeliveryOrder({
    required String restaurantId,
    required String addressId,
    required List<Map<String, dynamic>> items,
    required int subtotal,
    required int deliveryFee,
    required int taxAmount,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Authentication required.');
    final total = subtotal + deliveryFee + taxAmount;
    final orderNumber = 'GB-${DateTime.now().millisecondsSinceEpoch}';

    final order = await _client
        .from('orders')
        .insert({
          'user_id': user.id,
          'restaurant_id': restaurantId,
          'address_id': addressId,
          'order_number': orderNumber,
          'subtotal': subtotal,
          'delivery_fee': deliveryFee,
          'tax_amount': taxAmount,
          'total_amount': total,
          'status': 'pending',
        })
        .select('id, order_number')
        .single();

    final orderId = order['id'] as String;
    await _client.from('order_items').insert(items.map((item) => {...item, 'order_id': orderId}).toList());
    await _client.from('payments').insert({'order_id': orderId, 'method': 'cod', 'status': 'pending', 'amount': total});
    return orderId;
  }

  Future<OrderSummary?> fetchOrder(String id) async {
    final row = await _client
        .from('orders')
        .select('*, restaurants(name), order_items(name_snapshot, quantity, unit_price)')
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return OrderSummary.fromJson(row);
  }

  Future<List<OrderSummary>> fetchOrders() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];
    final rows = await _client
        .from('orders')
        .select('*, restaurants(name), order_items(name_snapshot, quantity, unit_price)')
        .eq('user_id', user.id)
        .order('placed_at', ascending: false);
    return (rows as List).map((row) => OrderSummary.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchOrders() {
    final user = _client.auth.currentUser;
    if (user == null) return const Stream.empty();
    return _client.from('orders').stream(primaryKey: ['id']).eq('user_id', user.id).order('placed_at').map((rows) => rows);
  }
}
