import 'package:flutter/material.dart';
import 'package:gb_foodhub/core/theme/app_theme.dart';
import 'package:gb_foodhub/core/widgets/shell_scaffold.dart';
import 'package:gb_foodhub/features/home/data/demo_catalog.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellScaffold(
      index: 0,
      onTap: (i) => _go(context, i),
      child: const _HomeBody(),
    );
  }
}

void _go(BuildContext context, int i) {
  final paths = ['/', '/search', '/orders', '/favorites', '/profile'];
  context.go(paths[i]);
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('GB FoodHub', style: TextStyle(fontWeight: FontWeight.w800)),
          leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
          actions: [IconButton(icon: const Icon(Icons.shopping_bag_outlined), onPressed: () => context.go('/cart'))],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverList.list(
            children: [
              const Text('Hello, Zeeshan!', style: TextStyle(color: Colors.grey)),
              const Text('Gilgit, PK', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              TextField(
                readOnly: true,
                onTap: () => context.go('/search'),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: "Search for 'Mamtoo' or 'Apricot'..."),
              ),
              const SizedBox(height: 24),
              Container(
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
                        child: Text('30% OFF Traditional Dishes\nEnjoy the authentic taste of Gilgit today.',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
                        child: Image.network(demoFoods[1].imageUrl, fit: BoxFit.cover, height: double.infinity),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _SectionHeader(title: 'Explore Categories', action: 'View All'),
              const SizedBox(height: 14),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _Category(icon: Icons.restaurant, label: 'Traditional', active: true),
                    _Category(icon: Icons.lunch_dining, label: 'Fast Food'),
                    _Category(icon: Icons.icecream, label: 'Desserts'),
                    _Category(icon: Icons.local_bar, label: 'Drinks'),
                  ],
                ),
              ),
              _SectionHeader(title: 'Featured Restaurants', action: 'See More'),
              const SizedBox(height: 14),
              SizedBox(
                height: 238,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: demoRestaurants.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 18),
                  itemBuilder: (_, index) => _RestaurantCard(index: index),
                ),
              ),
              const SizedBox(height: 28),
              _SectionHeader(title: 'Restaurants Near You', action: 'View Map'),
              const SizedBox(height: 14),
              for (final restaurant in demoRestaurants)
                Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.network(restaurant.imageUrl, width: 78, height: 78, fit: BoxFit.cover),
                    ),
                    title: Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${restaurant.cuisine}\n★ ${restaurant.rating} • ${restaurant.deliveryFee}'),
                    trailing: const Icon(Icons.favorite_border),
                    onTap: () => context.go('/restaurant/${restaurant.id}'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action});
  final String title;
  final String action;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(action, style: const TextStyle(color: AppColors.burnt, fontWeight: FontWeight.w600)),
        ],
      );
}

class _Category extends StatelessWidget {
  const _Category({required this.icon, required this.label, this.active = false});
  final IconData icon;
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 18),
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
            Text(label, style: TextStyle(color: active ? AppColors.burnt : Colors.grey.shade700)),
          ],
        ),
      );
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    final restaurant = demoRestaurants[index];
    return InkWell(
      onTap: () => context.go('/restaurant/${restaurant.id}'),
      child: SizedBox(
        width: 320,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(restaurant.imageUrl, height: 145, width: double.infinity, fit: BoxFit.cover),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(restaurant.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    Text('${restaurant.cuisine} • ${restaurant.eta}'),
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

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});
  @override
  Widget build(BuildContext context) => _SimpleCatalogPage(title: 'Search', index: 1);
}

class RestaurantListingPage extends StatelessWidget {
  const RestaurantListingPage({super.key});
  @override
  Widget build(BuildContext context) => _SimpleCatalogPage(title: 'Nearby in Skardu', index: 1);
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) => _SimpleCatalogPage(title: 'Your Favorites', index: 3);
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Order Out for Delivery\nWeekend Feast\nSecurity Update')));
}

class RestaurantDetailsPage extends StatelessWidget {
  const RestaurantDetailsPage({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final restaurant = demoRestaurants.firstWhere((r) => r.id == id, orElse: () => demoRestaurants.first);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: context.pop),
            flexibleSpace: FlexibleSpaceBar(background: Image.network(restaurant.imageUrl, fit: BoxFit.cover)),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(restaurant.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                      Text('${restaurant.cuisine}\n★ ${restaurant.rating} • ${restaurant.eta} • ${restaurant.deliveryFee}'),
                    ]),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Appetizers', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                for (final item in demoFoods)
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(item.imageUrl, width: 96, fit: BoxFit.cover)),
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('${item.description}\nPKR ${item.price}'),
                      trailing: IconButton.filled(onPressed: () => context.go('/food/${item.id}'), icon: const Icon(Icons.add)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton(onPressed: () => context.go('/cart'), child: const Text('3 Items    View Cart    PKR 3,320')),
      ),
    );
  }
}

class FoodDetailsPage extends StatelessWidget {
  const FoodDetailsPage({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final item = demoFoods.firstWhere((f) => f.id == id, orElse: () => demoFoods.first);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(expandedHeight: 340, flexibleSpace: FlexibleSpaceBar(background: Image.network(item.imageUrl, fit: BoxFit.cover))),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text(item.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900))),
                      Text('PKR\n${item.price}', style: const TextStyle(fontSize: 24, color: AppColors.burnt, fontWeight: FontWeight.w900)),
                    ]),
                    const Divider(height: 32),
                    const Text('DESCRIPTION', style: TextStyle(color: AppColors.burnt, fontWeight: FontWeight.w800)),
                    Text('${item.description}. Hand-kneaded dough, local herbs, mountain spices, and a crisp flavorful center.'),
                  ]),
                ),
              ),
              const SizedBox(height: 22),
              const Text('Extra Toppings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              for (final t in ['Extra Spiced Beef +PKR 250', 'Local Herbs Mix +PKR 80', 'Green Chili Dip +PKR 50'])
                Card(child: RadioListTile(value: t, groupValue: '', onChanged: (_) {}, title: Text(t))),
              TextField(maxLines: 4, decoration: const InputDecoration(hintText: 'e.g., No onions, extra spicy, etc.')),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton(onPressed: () => context.go('/cart'), child: Text('TOTAL PRICE PKR ${item.price}    Add to Cart')),
      ),
    );
  }
}

class _SimpleCatalogPage extends StatelessWidget {
  const _SimpleCatalogPage({required this.title, required this.index});
  final String title;
  final int index;
  @override
  Widget build(BuildContext context) => ShellScaffold(
        index: index,
        onTap: (i) => _go(context, i),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 56),
            Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            const TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search for food, restaurants, or dishes...')),
            const SizedBox(height: 24),
            for (final food in demoFoods)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(food.imageUrl, width: 96, fit: BoxFit.cover)),
                  title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('${food.description}\nRs. ${food.price}'),
                  trailing: IconButton.filled(onPressed: () => context.go('/food/${food.id}'), icon: const Icon(Icons.add)),
                ),
              ),
          ],
        ),
      );
}

