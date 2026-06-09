abstract interface class OrderRepository {
  Future<String> placeCashOnDeliveryOrder({
    required String restaurantId,
    required String addressId,
    required List<Map<String, dynamic>> items,
    required int subtotal,
    required int deliveryFee,
    required int taxAmount,
  });

  Stream<List<Map<String, dynamic>>> watchOrders();
}

