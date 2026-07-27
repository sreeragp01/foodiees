import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingKey, true);
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = [
      _OPage(emoji: '🛵', title: l.onboard1Title, sub: l.onboard1Sub,
          grad: [const Color(0xFFFF6B35), const Color(0xFFFF8C5A)]),
      _OPage(emoji: '⚡', title: l.onboard2Title, sub: l.onboard2Sub,
          grad: [const Color(0xFF2ECC71), const Color(0xFF27AE60)]),
      _OPage(emoji: '📍', title: l.onboard3Title, sub: l.onboard3Sub,
          grad: [const Color(0xFF6C63FF), const Color(0xFF5A52D5)]),
    ];

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: pages.length,
            itemBuilder: (_, i) => _OnboardPage(page: pages[i]),
          ),
          // Skip button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(l.skip,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    )),
                ),
              ),
            ),
          ),
          // Bottom controls
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(28, 20, 28,
                  MediaQuery.of(context).padding.bottom + 24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
              ),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _ctrl,
                    count: pages.length,
                    effect: const WormEffect(
                      dotWidth: 10, dotHeight: 10,
                      activeDotColor: Colors.white,
                      dotColor: Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _page == pages.length - 1
                        ? _OButton(
                            key: const ValueKey('start'),
                            label: l.getStarted,
                            onTap: _finish,
                            filled: true,
                          )
                        : _OButton(
                            key: const ValueKey('next'),
                            label: l.next,
                            onTap: () => _ctrl.nextPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            ),
                            filled: false,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OPage {
  final String emoji, title, sub;
  final List<Color> grad;
  const _OPage({required this.emoji, required this.title, required this.sub, required this.grad});
}

class _OnboardPage extends StatefulWidget {
  final _OPage page;
  const _OnboardPage({super.key, required this.page});
  @override State<_OnboardPage> createState() => _OnboardPageState();
}

class _OnboardPageState extends State<_OnboardPage> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale, _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
    _scale = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _c, curve: Curves.easeIn));
    _slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: widget.page.grad,
            begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 160),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 180, height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(widget.page.emoji,
                        style: const TextStyle(fontSize: 88)),
                  ),
                ),
              ),
              const SizedBox(height: 52),
              SlideTransition(
                position: _slide,
                child: FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      Text(widget.page.title,
                        style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 28,
                          fontWeight: FontWeight.w700, color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(widget.page.sub,
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 15,
                          color: Colors.white.withOpacity(0.85), height: 1.6,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;
  const _OButton({super.key, required this.label, required this.onTap, required this.filled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: filled ? null : Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Text(label,
            style: TextStyle(
              fontFamily: 'Poppins', fontSize: 16,
              fontWeight: FontWeight.w700,
              color: filled ? AppColors.primary : Colors.white,
            )),
        ),
      ),
    );
  }
}
