import 'package:flutter/material.dart';
import 'package:gb_foodhub/core/theme/app_theme.dart';
import 'package:gb_foodhub/core/widgets/gb_button.dart';
import 'package:gb_foodhub/core/widgets/shell_scaffold.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => ShellScaffold(
        index: 4,
        onTap: (i) {
          final paths = ['/', '/search', '/orders', '/favorites', '/profile'];
          context.go(paths[i]);
        },
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 56),
          const Card(child: Padding(padding: EdgeInsets.all(28), child: Column(children: [CircleAvatar(radius: 42), Text('Zeeshan Ahmed', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), Text('GB Gold Member • Skardu')]))),
          const SizedBox(height: 24),
          _NavTile('My Profile', Icons.person_outline, '/edit-profile'),
          _NavTile('Order History', Icons.history, '/orders'),
          _NavTile('Saved Restaurants', Icons.favorite, '/favorites'),
          _NavTile('Payment Methods', Icons.payments_outlined, '/checkout'),
          _NavTile('Address Management', Icons.location_on_outlined, '/addresses'),
          _NavTile('Settings', Icons.settings_outlined, '/settings'),
          _NavTile('Logout', Icons.logout, '/login'),
        ]),
      );
}

class _NavTile extends StatelessWidget {
  const _NavTile(this.title, this.icon, this.path);
  final String title;
  final IconData icon;
  final String path;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(leading: Icon(icon, color: AppColors.burnt), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: () => context.go(path)));
}

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});
  @override
  Widget build(BuildContext context) => _FormPage(title: 'Edit Profile', fields: const [
        TextField(decoration: InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline))),
        SizedBox(height: 16),
        TextField(decoration: InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined))),
        SizedBox(height: 16),
        TextField(decoration: InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined))),
      ], button: 'Save Changes');
}

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});
  @override
  Widget build(BuildContext context) => _FormPage(title: 'Change Password', fields: const [
        TextField(obscureText: true, decoration: InputDecoration(labelText: 'Old Password', prefixIcon: Icon(Icons.lock_outline))),
        SizedBox(height: 16),
        TextField(obscureText: true, decoration: InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.key))),
        SizedBox(height: 16),
        TextField(obscureText: true, decoration: InputDecoration(labelText: 'Confirm New Password', prefixIcon: Icon(Icons.verified_user_outlined))),
      ], button: 'Update Password');
}

class AddressPage extends StatelessWidget {
  const AddressPage({super.key});
  @override
  Widget build(BuildContext context) => _ListPage(title: 'Saved Addresses', children: const [
        TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search your addresses...')),
        Card(child: ListTile(leading: Icon(Icons.home), title: Text('Home'), subtitle: Text('Haji Camp Road, Satellite Town, Skardu'))),
        Card(child: ListTile(leading: Icon(Icons.work_outline), title: Text('Office'), subtitle: Text('GB IT Park, Main Airport Road'))),
        Card(child: ListTile(leading: Icon(Icons.fitness_center), title: Text('Power Gym'), subtitle: Text('Yadgar Chowk, City Center'))),
      ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => _ListPage(title: 'Settings', children: [
        const Card(child: ListTile(title: Text('Zeeshan Ahmed'), subtitle: Text('GB Gold Member • Skardu'))),
        SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Notifications'), subtitle: const Text('Order updates and promos')),
        SwitchListTile(value: false, onChanged: (_) {}, title: const Text('Dark Mode'), subtitle: const Text('Easy on the eyes')),
        SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Location Access'), subtitle: const Text('For faster delivery')),
        const Card(child: ListTile(title: Text('App Language'), trailing: Text('English'))),
        const Card(child: ListTile(title: Text('Account deletion option', style: TextStyle(color: Colors.red)), subtitle: Text('This action is permanent'))),
      ]);
}

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});
  @override
  Widget build(BuildContext context) => _ListPage(title: 'Reviews & Ratings', children: [
        const Card(child: Padding(padding: EdgeInsets.all(28), child: Center(child: Text('4.9\n★★★★★\nBased on 1.2k reviews', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900))))),
        for (final name in ['Zahra Hussain', 'Ali Raza', 'Kamran Ahmed'])
          Card(child: ListTile(title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('★★★★★\nThe local trout was cooked to perfection and delivery was fast.'))),
        GBButton(label: 'Write a Review', onPressed: () => context.go('/write-review')),
      ]);
}

class WriteReviewPage extends StatelessWidget {
  const WriteReviewPage({super.key});
  @override
  Widget build(BuildContext context) => _FormPage(title: 'Write a Review', fields: const [
        Card(child: ListTile(title: Text('Karakoram Bistro'), subtitle: Text('Ordered on Oct 24, 2023'))),
        SizedBox(height: 26),
        Center(child: Text('How was your experience?\n☆☆☆☆☆', textAlign: TextAlign.center, style: TextStyle(fontSize: 28))),
        SizedBox(height: 20),
        TextField(maxLines: 6, decoration: InputDecoration(labelText: 'Your Review', hintText: 'Tell us what you loved about the food and service...')),
      ], button: 'Submit Review');
}

class _FormPage extends StatelessWidget {
  const _FormPage({required this.title, required this.fields, required this.button});
  final String title;
  final List<Widget> fields;
  final String button;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(padding: const EdgeInsets.all(24), children: fields),
        bottomNavigationBar: Padding(padding: const EdgeInsets.all(24), child: GBButton(label: button, onPressed: () => context.pop())),
      );
}

class _ListPage extends StatelessWidget {
  const _ListPage({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: ListView(padding: const EdgeInsets.all(24), children: children));
}

