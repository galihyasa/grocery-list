import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';
import 'main_navigation_screen.dart';

void replaceAll(BuildContext context, Widget screen) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => screen),
    (_) => false,
  );
}

class SplashScreen extends StatefulWidget {
  final AuthService auth;
  const SplashScreen({required this.auth, super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? error;
  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    if (error != null) setState(() => error = null);
    try {
      final wait = Future<void>.delayed(const Duration(milliseconds: 950));
      final user = await widget.auth.restore();
      await wait;
      if (!mounted) return;
      replaceAll(
        context,
        user == null
            ? LoginScreen(auth: widget.auth)
            : MainNavigationScreen(auth: widget.auth, user: user),
      );
    } catch (e) {
      if (mounted) setState(() => error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: pad,
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: 0, end: 1),
          builder: (_, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(scale: .85 + .15 * value, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/icons/logo.png', height: 86),
              const SizedBox(height: 16),
              Text('Grocery List', style: heading.copyWith(fontSize: 30)),
              const SizedBox(height: 8),
              const Text(
                'Belanja lebih mudah, hidup lebih teratur.',
                style: secondary,
                textAlign: TextAlign.center,
              ),
              if (error != null) ...[
                Text(error!),
                TextButton(onPressed: start, child: const Text('Coba lagi')),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
