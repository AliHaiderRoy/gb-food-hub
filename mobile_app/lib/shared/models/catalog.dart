class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.imageUrl,
    required this.rating,
    required this.eta,
    required this.deliveryFee,
  });

  final String id;
  final String name;
  final String cuisine;
  final String imageUrl;
  final double rating;
  final String eta;
  final String deliveryFee;

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        id: json['id'] as String,
        name: json['name'] as String,
        cuisine: json['cuisine'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        eta: json['eta'] as String? ?? '25-30 min',
        deliveryFee: json['delivery_fee'] as String? ?? 'Free Delivery',
      );
}

class FoodItem {
  const FoodItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.rating,
  });

  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String imageUrl;
  final int price;
  final double rating;

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'] as String,
        restaurantId: json['restaurant_id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        price: json['price'] as int? ?? 0,
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
      );
}
