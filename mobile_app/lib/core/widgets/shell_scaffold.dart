import 'package:flutter/material.dart';
import 'package:gb_foodhub/core/theme/app_theme.dart';

class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    required this.child,
    required this.index,
    required this.onTap,
    this.drawer,
    super.key,
  });

  final Widget child;
  final int index;
  final ValueChanged<int> onTap;
  final Widget? drawer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: drawer,
      body: child,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 28)],
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: onTap,
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFFFFDFC7),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.burnt), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
            NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite, color: AppColors.burnt), label: 'Favorites'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.burnt), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

