import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gb_foodhub/core/layout/responsive_content.dart';
import 'package:gb_foodhub/core/theme/app_theme.dart';
import 'package:gb_foodhub/core/widgets/app_drawer.dart';
import 'package:gb_foodhub/core/routing/navigation_helpers.dart';
import 'package:gb_foodhub/core/widgets/gb_back_button.dart';
import 'package:gb_foodhub/core/widgets/shell_scaffold.dart';
import 'package:gb_foodhub/features/auth/presentation/auth_providers.dart';
import 'package:gb_foodhub/features/cart/presentation/cart_helpers.dart';
import 'package:gb_foodhub/features/cart/presentation/cart_providers.dart';
import 'package:gb_foodhub/features/home/presentation/catalog_providers.dart';
import 'package:gb_foodhub/shared/models/catalog.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellScaffold(
      index: 0,
      onTap: (i) => _go(context, i),
      drawer: const AppDrawer(),
      child: const _HomeBody(),
    );
  }
}

void _go(BuildContext context, int i) {
  final paths = ['/', '/search', '/orders', '/favorites', '/profile'];
  context.go(paths[i]);
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
    final restaurantsAsync = ref.watch(restaurantsProvider(selectedCategoryId));
    final featuredAsync = ref.watch(featuredRestaurantsProvider);
    final greeting = profile?.fullName.split(' ').first ?? 'Guest';

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('GB FoodHub', style: TextStyle(fontWeight: FontWeight.w800)),
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: const [CartIconButton()],
        ),
        SliverToBoxAdapter(
          child: ResponsiveContent(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hello, $greeting!', style: const TextStyle(color: Colors.grey)),
                  const Text('Gilgit, PK', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 24),
                  TextField(
                    readOnly: true,
                    onTap: () => context.go('/search'),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: "Search for 'Mamtoo' or 'Apricot'...",
                    ),
                  ),
                  const SizedBox(height: 24),
                  _PromoBanner(),
                  const SizedBox(height: 32),
                  _SectionHeader(
                    title: 'Explore Categories',
                    action: 'View All',
                    onAction: () => context.push('/restaurants'),
                  ),
                  const SizedBox(height: 14),
                  categoriesAsync.when(
                    loading: () => const _HorizontalLoader(height: 96),
                    error: (e, _) => _ErrorText(message: e.toString()),
                    data: (categories) => SizedBox(
                      height: 96,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _CategoryChip(
                            label: 'All',
                            icon: Icons.apps,
                            active: selectedCategoryId == null,
                            onTap: () => ref.read(selectedCategoryIdProvider.notifier).state = null,
                          ),
                          for (final category in categories)
                            _CategoryChip(
                              label: category.name,
                              icon: category.iconData,
                              active: selectedCategoryId == category.id,
                              onTap: () => ref.read(selectedCategoryIdProvider.notifier).state = category.id,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionHeader(
                    title: 'Featured Restaurants',
                    action: 'See More',
                    onAction: () => context.push('/restaurants'),
                  ),
                  const SizedBox(height: 14),
                  featuredAsync.when(
                    loading: () => const _HorizontalLoader(height: 260),
                    error: (e, _) => _ErrorText(message: e.toString()),
                    data: (restaurants) => restaurants.isEmpty
                        ? const _EmptyText('No featured restaurants yet.')
                        : _FeaturedRestaurantsRow(restaurants: restaurants),
                  ),
                  const SizedBox(height: 28),
                  _SectionHeader(
                    title: 'Restaurants Near You',
                    action: 'View Map',
                    onAction: () => context.push('/restaurants'),
                  ),
                  const SizedBox(height: 14),
                  restaurantsAsync.when(
                    loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
                    error: (e, _) => _ErrorText(message: e.toString()),
                    data: (restaurants) => restaurants.isEmpty
                        ? const _EmptyText('No restaurants match this category.')
                        : Column(
                            children: [
                              for (final restaurant in restaurants)
                                _NearbyTile(restaurant: restaurant),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(colors: [AppColors.orange, AppColors.burnt]),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                '30% OFF Traditional Dishes\nEnjoy the authentic taste of Gilgit today.',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
              child: CachedNetworkImage(
                imageUrl: 'https://images.unsplash.com/photo-1496116218417-1a781b1c416c?auto=format&fit=crop&w=900&q=80',
                fit: BoxFit.cover,
                height: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action, this.onAction});
  final String title;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(
            onPressed: onAction,
            child: Text(action, style: const TextStyle(color: AppColors.burnt, fontWeight: FontWeight.w600)),
          ),
        ],
      );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: 72,
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: active ? AppColors.burnt : const Color(0xFFEFEFF1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: active ? Colors.white : Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: active ? AppColors.burnt : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _FeaturedRestaurantsRow extends StatefulWidget {
  const _FeaturedRestaurantsRow({required this.restaurants});
  final List<Restaurant> restaurants;

  @override
  State<_FeaturedRestaurantsRow> createState() => _FeaturedRestaurantsRowState();
}

class _FeaturedRestaurantsRowState extends State<_FeaturedRestaurantsRow> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    _controller.animateTo(
      (_controller.offset + delta).clamp(0, _controller.position.maxScrollExtent),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _CarouselButton(icon: Icons.chevron_left, onTap: () => _scrollBy(-responsiveCardWidth(context) - 18)),
            const SizedBox(width: 8),
            _CarouselButton(icon: Icons.chevron_right, onTap: () => _scrollBy(responsiveCardWidth(context) + 18)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 260,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemCount: widget.restaurants.length,
            separatorBuilder: (_, __) => const SizedBox(width: 18),
            itemBuilder: (_, index) => _RestaurantCard(restaurant: widget.restaurants[index]),
          ),
        ),
      ],
    );
  }
}

class _CarouselButton extends StatelessWidget {
  const _CarouselButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF6B7280),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 36, height: 36, child: Icon(icon, color: Colors.white, size: 22)),
        ),
      );
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/restaurant/${restaurant.id}'),
      child: SizedBox(
        width: responsiveCardWidth(context),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CachedNetworkImage(
                imageUrl: restaurant.imageUrl,
                height: 145,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${restaurant.cuisine} • ${restaurant.eta}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyTile extends StatelessWidget {
  const _NearbyTile({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 14),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: CachedNetworkImage(
              imageUrl: restaurant.imageUrl,
              width: 78,
              height: 78,
              fit: BoxFit.cover,
            ),
          ),
          title: Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(
            '${restaurant.cuisine}\n★ ${restaurant.rating} • ${restaurant.deliveryFee}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.favorite_border),
          onTap: () => context.push('/restaurant/${restaurant.id}'),
        ),
      );
}

class _HorizontalLoader extends StatelessWidget {
  const _HorizontalLoader({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: const Center(child: CircularProgressIndicator()),
      );
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(message, style: const TextStyle(color: Colors.red)),
      );
}

class _EmptyText extends StatelessWidget {
  const _EmptyText(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(message, style: const TextStyle(color: Colors.grey)),
      );
}

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text;
    final results = ref.watch(foodSearchProvider(query));

    return ShellScaffold(
      index: 1,
      onTap: (i) => _go(context, i),
      child: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 56),
            const Text('Search', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search for food, restaurants, or dishes...',
              ),
            ),
            const SizedBox(height: 24),
            results.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorText(message: e.toString()),
              data: (foods) => foods.isEmpty
                  ? const _EmptyText('No dishes found.')
                  : Column(
                      children: [
                        for (final food in foods) _FoodTile(food: food),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class RestaurantListingPage extends ConsumerWidget {
  const RestaurantListingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
    final restaurants = ref.watch(restaurantsProvider(selectedCategoryId));

    return ShellScaffold(
      index: 1,
      onTap: (i) => _go(context, i),
      child: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 56),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => navigateBack(context),
                ),
                const Expanded(
                  child: Text('Restaurants in Gilgit', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            restaurants.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorText(message: e.toString()),
              data: (items) => items.isEmpty
                  ? const _EmptyText('No restaurants available.')
                  : Column(children: [for (final r in items) _NearbyTile(restaurant: r)]),
            ),
          ],
        ),
      ),
    );
  }
}

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredRestaurantsProvider);

    return ShellScaffold(
      index: 3,
      onTap: (i) => _go(context, i),
      child: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 56),
            const Text('Your Favorites', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            featured.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorText(message: e.toString()),
              data: (items) => items.isEmpty
                  ? const _EmptyText('Save restaurants from the home screen.')
                  : Column(children: [for (final r in items) _NearbyTile(restaurant: r)]),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Text('Order Out for Delivery\nWeekend Feast\nSecurity Update'),
        ),
      );
}

class RestaurantDetailsPage extends ConsumerWidget {
  const RestaurantDetailsPage({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurant = ref.watch(restaurantProvider(id));
    final menu = ref.watch(restaurantMenuProvider(id));

    return restaurant.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: _ErrorText(message: e.toString())),
      data: (data) {
        if (data == null) {
          return Scaffold(appBar: AppBar(), body: const _EmptyText('Restaurant not found.'));
        }
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                leading: const GbBackButton(),
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(imageUrl: data.imageUrl, fit: BoxFit.cover),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList.list(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                            Text('${data.cuisine}\n★ ${data.rating} • ${data.eta} • ${data.deliveryFee}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('Menu', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    menu.when(
                      loading: () => const Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
                      error: (e, _) => _ErrorText(message: e.toString()),
                      data: (items) => items.isEmpty
                          ? const _EmptyText('No menu items available.')
                          : Column(children: [for (final item in items) _FoodTile(food: item, restaurantName: data.name, deliveryFee: _parseDeliveryFee(data.deliveryFee))]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Consumer(
            builder: (context, ref, _) {
              final count = ref.watch(cartProvider.select((c) => c.itemCount));
              return Padding(
                padding: const EdgeInsets.all(20),
                child: FilledButton(
                  onPressed: () => context.push('/cart'),
                  child: Text(count > 0 ? 'View Cart ($count items)' : 'View Cart'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class FoodDetailsPage extends ConsumerWidget {
  const FoodDetailsPage({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(foodItemProvider(id));

    return itemAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: _ErrorText(message: e.toString())),
      data: (item) {
        if (item == null) {
          return Scaffold(appBar: AppBar(), body: const _EmptyText('Dish not found.'));
        }
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 340,
                leading: const GbBackButton(),
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(imageUrl: item.imageUrl, fit: BoxFit.cover),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList.list(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                                  ),
                                ),
                                Text(
                                  'PKR\n${item.price}',
                                  style: const TextStyle(fontSize: 24, color: AppColors.burnt, fontWeight: FontWeight.w900),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            const Text('DESCRIPTION', style: TextStyle(color: AppColors.burnt, fontWeight: FontWeight.w800)),
                            Text(item.description),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Consumer(
            builder: (context, ref, _) {
              final restaurant = ref.watch(restaurantProvider(item.restaurantId)).valueOrNull;
              return Padding(
                padding: const EdgeInsets.all(20),
                child: FilledButton(
                  onPressed: () => addFoodToCart(
                    context,
                    ref,
                    item: item,
                    restaurantName: restaurant?.name,
                    deliveryFee: restaurant == null ? 150 : _parseDeliveryFee(restaurant.deliveryFee),
                  ),
                  child: Text('Add to Cart • PKR ${item.price}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _FoodTile extends ConsumerWidget {
  const _FoodTile({required this.food, this.restaurantName, this.deliveryFee = 150});
  final FoodItem food;
  final String? restaurantName;
  final int deliveryFee;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(14),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(imageUrl: food.imageUrl, width: 96, height: 72, fit: BoxFit.cover),
          ),
          title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(
            '${food.categoryName ?? food.description}\nPKR ${food.price}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton.filled(
            onPressed: () => addFoodToCart(context, ref, item: food, restaurantName: restaurantName, deliveryFee: deliveryFee),
            icon: const Icon(Icons.add),
          ),
          onTap: () => context.push('/food/${food.id}'),
        ),
      );
}

int _parseDeliveryFee(String value) {
  if (value.toLowerCase().contains('free')) return 0;
  final match = RegExp(r'(\d+)').firstMatch(value);
  return match == null ? 150 : int.parse(match.group(1)!);
}
