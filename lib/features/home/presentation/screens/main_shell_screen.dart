import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

class MainShellScreen extends ConsumerWidget {
  final Widget child;
  const MainShellScreen({super.key, required this.child});

  static const _tabs = [
    AppRoutes.home, AppRoutes.search,
    AppRoutes.orders, AppRoutes.cart, AppRoutes.profile,
  ];

  int _idx(String loc) {
    for (int i = 0; i < _tabs.length; i++) {
      if (loc.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartCountProvider);
    final loc       = GoRouterState.of(context).uri.toString();
    final idx       = _idx(loc);
    final l         = AppLocalizations.of(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface : AppColors.surface,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.07),
                blurRadius: 16, offset: const Offset(0, -2)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home,
                    label: l.home, active: idx == 0,
                    onTap: () => context.go(AppRoutes.home)),
                _NavItem(icon: Icons.search_outlined, activeIcon: Icons.search,
                    label: l.search, active: idx == 1,
                    onTap: () => context.go(AppRoutes.search)),
                _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long,
                    label: l.orders, active: idx == 2,
                    onTap: () => context.go(AppRoutes.orders)),
                _NavItem(
                    icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag,
                    label: l.cart, active: idx == 3,
                    badge: cartCount > 0 ? '$cartCount' : null,
                    onTap: () => context.go(AppRoutes.cart)),
                _NavItem(icon: Icons.person_outline, activeIcon: Icons.person,
                    label: l.profile, active: idx == 4,
                    onTap: () => context.go(AppRoutes.profile)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final String? badge;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.activeIcon,
    required this.label, required this.active, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textHint;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            badge != null
                ? badges.Badge(
                    badgeContent: Text(badge!,
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                    badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.error, padding: EdgeInsets.all(4)),
                    child: Icon(active ? activeIcon : icon, color: color, size: 24),
                  )
                : Icon(active ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(
              fontSize: 10, fontFamily: 'Poppins',
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: color,
            )),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3, width: active ? 18 : 0,
              decoration: BoxDecoration(
                color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
            ),
          ],
        ),
      ),
    );
  }
}
