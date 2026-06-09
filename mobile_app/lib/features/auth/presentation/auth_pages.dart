import 'package:flutter/material.dart';
import 'package:gb_foodhub/core/theme/app_theme.dart';
import 'package:gb_foodhub/core/widgets/gb_button.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: InkWell(
          onTap: () => context.go('/onboarding'),
          child: const Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              CircleAvatar(radius: 48, backgroundColor: Colors.white, child: Icon(Icons.restaurant, color: AppColors.burnt, size: 48)),
              SizedBox(height: 24),
              Text('GB FoodHub', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.burnt)),
              SizedBox(height: 220),
              Text('Bringing the Taste of GB to Your Doorstep'),
            ]),
          ),
        ),
      );
}

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => context.go('/login'), child: const Text('Skip'))),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: Image.network('https://images.unsplash.com/photo-1543352634-a1c51d9f1fa7?auto=format&fit=crop&w=900&q=80', height: 420, fit: BoxFit.cover),
                ),
                const SizedBox(height: 36),
                const Text('Discover Local Flavors', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 14),
                const Text('Explore the best restaurants and local delicacies from across the region.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
                const Spacer(),
                GBButton(label: 'Next', onPressed: () => context.go('/login')),
              ],
            ),
          ),
        ),
      );
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Welcome Back',
        subtitle: 'Login to order your favorite local food',
        button: 'Login',
        onSubmit: () => context.go('/'),
        footer: TextButton(onPressed: () => context.go('/register'), child: const Text("Don't have an account? Sign Up")),
        fields: [
          const TextField(decoration: InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined), hintText: 'name@example.com')),
          const SizedBox(height: 14),
          TextField(
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: TextButton(onPressed: () => context.go('/forgot-password'), child: const Text('Forgot?')),
            ),
          ),
        ],
      );
}

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});
  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Create Account',
        subtitle: 'Join our community and taste the height of Gilgit-Baltistan freshness.',
        button: 'Sign Up',
        onSubmit: () => context.go('/otp'),
        footer: TextButton(onPressed: () => context.go('/login'), child: const Text('Already have an account? Login')),
        fields: const [
          TextField(decoration: InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline))),
          SizedBox(height: 14),
          TextField(decoration: InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined))),
          SizedBox(height: 14),
          TextField(decoration: InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined))),
          SizedBox(height: 14),
          TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline))),
        ],
      );
}

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});
  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Forgot Password',
        subtitle: 'Enter your email address to receive a reset link',
        button: 'Send Reset Link',
        onSubmit: () => context.go('/login'),
        footer: TextButton(onPressed: () => context.go('/login'), child: const Text('Back to Login')),
        fields: const [TextField(decoration: InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)))],
      );
}

class OtpPage extends StatelessWidget {
  const OtpPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('GB FoodHub')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Text('Verify OTP', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              const Text("We've sent a 4-digit code to your phone\n+92 300 XXX XXXX", textAlign: TextAlign.center),
              const SizedBox(height: 32),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(4, (i) => SizedBox(width: 64, child: TextField(textAlign: TextAlign.center, maxLength: 1, decoration: const InputDecoration(counterText: ''))))),
              const SizedBox(height: 32),
              GBButton(label: 'Verify & Proceed', onPressed: () => context.go('/')),
              TextButton(onPressed: () {}, child: const Text("Didn't receive the code? Resend")),
              const Spacer(),
            ],
          ),
        ),
      );
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({required this.title, required this.subtitle, required this.button, required this.onSubmit, required this.fields, required this.footer});
  final String title;
  final String subtitle;
  final String button;
  final VoidCallback onSubmit;
  final List<Widget> fields;
  final Widget footer;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const CircleAvatar(radius: 32, backgroundColor: AppColors.orange, child: Icon(Icons.restaurant, color: Colors.white)),
                  const SizedBox(height: 18),
                  const Text('GB FoodHub', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.burnt)),
                  const SizedBox(height: 34),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                        Text(subtitle),
                        const SizedBox(height: 28),
                        ...fields,
                        const SizedBox(height: 26),
                        GBButton(label: button, onPressed: onSubmit),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 24),
                  footer,
                ],
              ),
            ),
          ),
        ),
      );
}

