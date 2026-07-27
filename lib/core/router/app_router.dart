import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_routes.dart';
import '../../core/network/auth_provider.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/home/presentation/screens/main_shell_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/food/presentation/screens/food_detail_screen.dart';
import '../../features/food/presentation/screens/category_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/wishlist/presentation/screens/wishlist_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/checkout/presentation/screens/order_success_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) async {
      final isAuth    = authState.status == AuthStatus.authenticated;
      final isUnknown = authState.status == AuthStatus.unknown;
      final loc       = state.uri.path;

      // Still loading auth state
      if (isUnknown) return null;

      // Auth-required pages
      final protectedRoutes = [
        AppRoutes.home, AppRoutes.cart, AppRoutes.checkout,
        AppRoutes.orders, AppRoutes.profile, AppRoutes.wishlist,
        AppRoutes.settings, AppRoutes.editProfile, AppRoutes.addresses,
      ];

      final isProtected = protectedRoutes.any((r) => loc.startsWith(r));
      if (!isAuth && isProtected) return AppRoutes.login;

      // Already logged in → skip login/register
      if (isAuth && (loc == AppRoutes.login || loc == AppRoutes.register)) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (c, s) => _fade(c, s, const SplashScreen()),
      ),
      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (c, s) => _slide(c, s, const OnboardingScreen()),
      ),
      // Auth
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (c, s) => _slide(c, s, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (c, s) => _slide(c, s, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (c, s) => _slide(c, s, const ForgotPasswordScreen()),
      ),

      // Main shell (bottom nav)
      ShellRoute(
        pageBuilder: (c, s, child) => NoTransitionPage(child: MainShellScreen(child: child)),
        routes: [
          GoRoute(path: AppRoutes.home,     pageBuilder: (c, s) => _fade(c, s, const HomeScreen())),
          GoRoute(path: AppRoutes.search,   pageBuilder: (c, s) => _fade(c, s, const SearchScreen())),
          GoRoute(path: AppRoutes.wishlist, pageBuilder: (c, s) => _fade(c, s, const WishlistScreen())),
          GoRoute(path: AppRoutes.cart,     pageBuilder: (c, s) => _fade(c, s, const CartScreen())),
          GoRoute(path: AppRoutes.profile,  pageBuilder: (c, s) => _fade(c, s, const ProfileScreen())),
        ],
      ),

      // Food detail — push on top, can go back
      GoRoute(
        path: '${AppRoutes.foodDetail}/:id',
        pageBuilder: (c, s) => _slide(c, s, FoodDetailScreen(foodId: s.pathParameters['id']!)),
      ),

      // Category
      GoRoute(
        path: '${AppRoutes.category}/:name',
        pageBuilder: (c, s) => _slide(c, s, CategoryScreen(
          category: s.pathParameters['name']!,
        )),
      ),

      // Checkout — push, back goes to cart
      GoRoute(
        path: AppRoutes.checkout,
        pageBuilder: (c, s) => _slide(c, s, const CheckoutScreen()),
      ),

      // Order success — go() replaces stack, back → home
      GoRoute(
        path: '${AppRoutes.orderSuccess}/:id',
        pageBuilder: (c, s) => _fade(c, s, OrderSuccessScreen(orderId: s.pathParameters['id']!)),
      ),

      // Orders
      GoRoute(
        path: AppRoutes.orders,
        pageBuilder: (c, s) => _slide(c, s, const OrdersScreen()),
      ),
      GoRoute(
        path: '${AppRoutes.orderDetail}/:id',
        pageBuilder: (c, s) => _slide(c, s, OrderDetailScreen(orderId: s.pathParameters['id']!)),
      ),

      // Profile sub-pages
      GoRoute(
        path: AppRoutes.editProfile,
        pageBuilder: (c, s) => _slide(c, s, const EditProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (c, s) => _slide(c, s, const SettingsScreen()),
      ),
    ],

    errorPageBuilder: (c, s) => MaterialPage(
      child: Scaffold(
        body: Center(child: Text('Page not found: ${s.error}')),
      ),
    ),
  );
});

// ── Page transition helpers ───────────────────────────────────────
CustomTransitionPage _fade(BuildContext c, GoRouterState s, Widget child) {
  return CustomTransitionPage(
    key: s.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child),
  );
}

CustomTransitionPage _slide(BuildContext c, GoRouterState s, Widget child) {
  return CustomTransitionPage(
    key: s.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (_, anim, __, child) => SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
}
