import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/auth_provider.dart';
import '../../../../l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l    = AppLocalizations.of(context);
    final auth = ref.watch(authProvider);
    final name = auth.userName ?? 'User';
    final email = auth.userEmail ?? '';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Profile header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            title: Text(l.myProfile),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Avatar
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white, width: 2.5),
                        ),
                        child: Center(
                          child: Text(
                            name.isNotEmpty
                                ? name[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                                fontSize: 36,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Poppins'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins')),
                      Text(email,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                              fontFamily: 'Poppins')),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                // Stats
                Row(children: [
                  _Stat(icon: Icons.receipt_long_outlined,
                      label: 'Orders', value: '12'),
                  const SizedBox(width: 10),
                  _Stat(icon: Icons.favorite_outline,
                      label: 'Favourites', value: '8'),
                  const SizedBox(width: 10),
                  _Stat(icon: Icons.star_outline,
                      label: 'Reviews', value: '5'),
                ]),
                const SizedBox(height: 20),

                // Account
                _Section(title: 'Account', items: [
                  _Item(Icons.person_outline, l.editProfile,
                      () => context.push(AppRoutes.editProfile)),
                  _Item(Icons.location_on_outlined,
                      'Saved Addresses', () {}),
                  _Item(Icons.payment_outlined,
                      'Payment Methods', () {}),
                ]),
                const SizedBox(height: 12),

                // Orders & Activity
                _Section(title: 'Activity', items: [
                  _Item(Icons.receipt_long_outlined, l.myOrders,
                      () => context.go(AppRoutes.orders)),
                  _Item(Icons.favorite_outline, l.wishlist,
                      () => context.go(AppRoutes.wishlist)),
                  _Item(Icons.rate_review_outlined,
                      'My Reviews', () {}),
                ]),
                const SizedBox(height: 12),

                // Preferences
                _Section(title: 'Preferences', items: [
                  _Item(Icons.notifications_outlined,
                      l.notifications, () {}),
                  _Item(Icons.language_outlined, l.language,
                      () => context.push(AppRoutes.settings)),
                  _Item(Icons.dark_mode_outlined, l.appearance,
                      () => context.push(AppRoutes.settings)),
                ]),
                const SizedBox(height: 12),

                // Support
                _Section(title: 'Support', items: [
                  _Item(Icons.help_outline, l.helpSupport, () {}),
                  _Item(Icons.policy_outlined, l.privacyPolicy,
                      () {}),
                  _Item(Icons.info_outline, l.aboutApp, () {}),
                ]),
                const SizedBox(height: 12),

                // Logout
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness ==
                            Brightness.dark
                        ? AppColors.darkSurface
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.logout,
                          color: AppColors.error, size: 18),
                    ),
                    title: Text(l.logout,
                        style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins')),
                    onTap: () => _confirmLogout(context, ref, l),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(
      BuildContext context, WidgetRef ref, AppLocalizations l) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.logout),
        content: Text(l.logoutConfirm),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                minimumSize: Size.zero),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();

              if (!context.mounted) return;

              context.go(AppRoutes.splash);
            },
            child: Text(l.logout),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _Stat(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkSurface
                : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: AppColors.primary)),
            Text(label,
                style: Theme.of(context).textTheme.labelSmall),
          ]),
        ),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final List<_Item> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: AppColors.textSecondary)),
          ),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: List.generate(
                items.length,
                (i) => Column(children: [
                  items[i],
                  if (i < items.length - 1)
                    const Divider(height: 1, indent: 56),
                ]),
              ),
            ),
          ),
        ],
      );
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Item(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: AppColors.textPrimary),
        ),
        title: Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right,
            size: 17, color: AppColors.textHint),
        onTap: onTap,
      );
}
