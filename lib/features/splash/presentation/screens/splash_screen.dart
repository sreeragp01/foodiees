import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _bgCtrl;
  late AnimationController _logoCtrl;
  late AnimationController _itemsCtrl;
  late AnimationController _textCtrl;
  late AnimationController _orbitCtrl;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _orbitAngle;
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _itemsCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _orbitCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0, 0.4, curve: Curves.easeIn)));
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic));
    _orbitAngle = Tween<double>(begin: 0, end: 6.28).animate(_orbitCtrl);

    _fadeOut = const AlwaysStoppedAnimation(1.0);

    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _bgCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    _itemsCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1800));
    _navigate();
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 100));

    final authState = ref.read(authProvider);

    if (authState.status == AuthStatus.authenticated) {
      if (mounted) context.go(AppRoutes.home);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final onboarded =
        prefs.getBool(AppConstants.onboardingKey) ?? false;

    if (!mounted) return;

    if (onboarded) {
      context.go(AppRoutes.login);
    } else {
      context.go(AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _logoCtrl.dispose(); _itemsCtrl.dispose();
    _textCtrl.dispose(); _orbitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A), Color(0xFFFFAA7A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(top: -80, right: -60, child: _circle(220, Colors.white.withOpacity(0.06))),
            Positioned(bottom: -100, left: -60, child: _circle(280, Colors.white.withOpacity(0.06))),
            Positioned(top: size.height * 0.3, left: -40, child: _circle(120, Colors.white.withOpacity(0.04))),

            // Orbiting food emojis
            Center(
              child: AnimatedBuilder(
                animation: _orbitAngle,
                builder: (_, __) {
                  return SizedBox(
                    width: 280,
                    height: 280,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _orbitItem('🍕', _orbitAngle.value, 120),
                        _orbitItem('🍔', _orbitAngle.value + 1.05, 120),
                        _orbitItem('🍜', _orbitAngle.value + 2.09, 120),
                        _orbitItem('🍰', _orbitAngle.value + 3.14, 120),
                        _orbitItem('🍗', _orbitAngle.value + 4.19, 120),
                        _orbitItem('🥤', _orbitAngle.value + 5.24, 120),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Logo center
            Center(
              child: FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.15),
                            blurRadius: 30, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: const Center(
                      child: Text('🍴', style: TextStyle(fontSize: 44)),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom text
            Positioned(
              bottom: 80,
              left: 0, right: 0,
              child: SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textOpacity,
                  child: Column(
                    children: [
                      const Text(
                        'FOODY',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Order food, fast & fresh!',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.85),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      _LoadingDots(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  Widget _orbitItem(String emoji, double angle, double radius) {
    return AnimatedBuilder(
      animation: _itemsCtrl,
      builder: (_, __) {
        return Transform.translate(
          offset: Offset(
            radius * _sin(angle),
            -radius * _cos(angle) * 0.4,
          ),
          child: Opacity(
            opacity: _itemsCtrl.value,
            child: Text(emoji,
              style: TextStyle(fontSize: 24 + 4 * _cos(angle).abs())),
          ),
        );
      },
    );
  }

  double _sin(double angle) => math.sin(angle);
  double _cos(double angle) => math.cos(angle);
}

class _LoadingDots extends StatefulWidget {
  @override State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots> with TickerProviderStateMixin {
  late List<AnimationController> _ctrls;

  @override
  void initState() {
    super.initState();
    _ctrls = List.generate(3, (i) => AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600)));
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 180), () {
        if (mounted) _ctrls[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() { for (final c in _ctrls) c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) => AnimatedBuilder(
        animation: _ctrls[i],
        builder: (_, __) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8, height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.4 + 0.6 * _ctrls[i].value),
          ),
        ),
      )),
    );
  }
}
