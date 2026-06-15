import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gb_foodhub/features/home/data/catalog_repository.dart';
import 'package:gb_foodhub/services/supabase_service.dart';
import 'package:gb_foodhub/shared/models/catalog.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(supabaseClientProvider));
});

final categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchCategories();
});

final featuredRestaurantsProvider = FutureProvider<List<Restaurant>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchFeaturedRestaurants();
});

final restaurantsProvider = FutureProvider.family<List<Restaurant>, String?>((ref, categoryId) {
  return ref.watch(catalogRepositoryProvider).fetchRestaurants(categoryId: categoryId);
});

final restaurantProvider = FutureProvider.family<Restaurant?, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchRestaurant(id);
});

final restaurantMenuProvider = FutureProvider.family<List<FoodItem>, String>((ref, restaurantId) {
  return ref.watch(catalogRepositoryProvider).fetchFoodItems(restaurantId);
});

final foodSearchProvider = FutureProvider.family<List<FoodItem>, String>((ref, query) {
  return ref.watch(catalogRepositoryProvider).searchFoodItems(query);
});

final foodItemProvider = FutureProvider.family<FoodItem?, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchFoodItem(id);
});

final selectedCategoryIdProvider = StateProvider<String?>((ref) => null);
