import 'package:flutter/material.dart';
import 'package:gb_foodhub/core/theme/app_theme.dart';
import 'package:gb_foodhub/core/widgets/gb_button.dart';
import 'package:gb_foodhub/core/widgets/shell_scaffold.dart';
import 'package:gb_foodhub/features/home/data/demo_catalog.dart';
import 'package:go_router/go_router.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your Cart'), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.delete_outline))]),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            for (final item in demoFoods)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(item.imageUrl, width: 96, fit: BoxFit.cover)),
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(item.description),
                  trailing: Text('PKR\n${item.price}', style: const TextStyle(color: AppColors.burnt, fontWeight: FontWeight.w800)),
                ),
              ),
            const SizedBox(height: 22),
            const TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.local_offer_outlined), hintText: 'Apply Promo Code', suffixText: 'Apply')),
            const SizedBox(height: 22),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Bill Summary', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  SizedBox(height: 18),
                  _BillRow('Subtotal', 'PKR 3,000'),
                  _BillRow('Delivery Fee (GB Express)', 'PKR 150'),
                  _BillRow('Taxes & Charges', 'PKR 240'),
                  Divider(height: 26),
                  _BillRow('Total Pay', 'PKR 3,390', strong: true),
                ]),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Padding(padding: const EdgeInsets.all(24), child: GBButton(label: 'Proceed to Checkout', onPressed: () => context.go('/checkout'))),
      );
}

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Checkout'), actions: const [Padding(padding: EdgeInsets.all(16), child: Text('GB FoodHub'))]),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            Text('Delivery Address', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Card(child: ListTile(leading: Icon(Icons.location_on_outlined), title: Text('Home'), subtitle: Text('Sector 4, Near CM Secretariat, Skardu\n+92 345 6789123'), trailing: Text('Change'))),
            SizedBox(height: 24),
            Text('Payment Method', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Card(child: ListTile(leading: Icon(Icons.payments_outlined), title: Text('Cash on Delivery'))),
            Card(child: ListTile(leading: Icon(Icons.credit_card), title: Text('Credit / Debit'))),
            Card(child: ListTile(leading: Icon(Icons.account_balance_wallet_outlined), title: Text('EasyPaisa / JazzCash'))),
            SizedBox(height: 24),
            Text('Order Summary', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Card(child: Padding(padding: EdgeInsets.all(24), child: Column(children: [_BillRow('Subtotal', 'Rs. 1,490'), _BillRow('Delivery Fee', 'Rs. 150'), Divider(), _BillRow('Total', 'Rs. 1,640', strong: true)]))),
          ],
        ),
        bottomNavigationBar: Padding(padding: const EdgeInsets.all(24), child: GBButton(label: 'Place Order', onPressed: () => context.go('/success'))),
      );
}

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});
  @override
  Widget build(BuildContext context) => ShellScaffold(
        index: 2,
        onTap: (i) {
          final paths = ['/', '/search', '/orders', '/favorites', '/profile'];
          context.go(paths[i]);
        },
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 56),
            const Text('Order History', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            for (final order in ['Mountain Crust Pizza', 'Balti Kitchen Trad', 'Skardu Burger Hub'])
              Card(child: ListTile(title: Text(order, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('Oct 24, 2023 • 12:45 PM\nRs. 2,450'), trailing: FilledButton(onPressed: () => context.go('/tracking/GB-82910'), child: const Text('Details')))),
          ],
        ),
      );
}

class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('GB FoodHub\nOrder #$id')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            Card(child: Padding(padding: EdgeInsets.all(24), child: Text('ESTIMATED ARRIVAL\n12 - 18 mins', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.burnt)))),
            Card(child: Padding(padding: EdgeInsets.all(24), child: Text('✓ Order Confirmed\n✓ Preparing your meal\n🚚 Out for Delivery\n○ Delivered'))),
            Card(child: ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('Junaid Khan'), subtitle: Text('4.9 (200+ orders)'), trailing: Icon(Icons.phone))),
          ],
        ),
        bottomNavigationBar: Padding(padding: const EdgeInsets.all(24), child: GBButton(label: 'Help & Support', icon: Icons.support_agent, onPressed: () {})),
      );
}

class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const CircleAvatar(radius: 68, backgroundColor: AppColors.burnt, child: Icon(Icons.check, color: Colors.white, size: 58)),
            const SizedBox(height: 34),
            const Text('Order Placed Successfully!', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.burnt)),
            const SizedBox(height: 16),
            const Text('Your delicious meal is being prepared with local love in Gilgit.', textAlign: TextAlign.center),
            const SizedBox(height: 34),
            const Card(child: Padding(padding: EdgeInsets.all(24), child: Column(children: [_BillRow('Order ID', '#GB-882941-F'), _BillRow('Est. Delivery Time', '35-45 mins'), _BillRow('Total Amount Paid', 'PKR 2,450.00', strong: true)]))),
            const SizedBox(height: 24),
            GBButton(label: 'Track My Order', icon: Icons.local_shipping, onPressed: () => context.go('/tracking/GB-882941-F')),
            TextButton(onPressed: () => context.go('/'), child: const Text('Back to Home')),
          ]),
        ),
      );
}

class _BillRow extends StatelessWidget {
  const _BillRow(this.label, this.value, {this.strong = false});
  final String label;
  final String value;
  final bool strong;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(fontSize: strong ? 22 : 15, fontWeight: strong ? FontWeight.w900 : FontWeight.w400)),
          Text(value, style: TextStyle(fontSize: strong ? 22 : 15, fontWeight: FontWeight.w900, color: strong ? AppColors.burnt : null)),
        ]),
      );
}

