import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/food_api_endpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/network/auth_provider.dart';
import '../../../food/presentation/providers/food_providers.dart';
import '../../../../shared/widgets/food_card.dart';
import '../../../../shared/widgets/shimmer_loader.dart';


class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l         = AppLocalizations.of(context);
    final auth      = ref.watch(authProvider);
    final popular   = ref.watch(popularFoodsProvider);
    final nearYou   = ref.watch(nearYouFoodsProvider);
    final isDark    = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverAppBar(
            floating: true, snap: true, pinned: false,
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
            elevation: 0,
            toolbarHeight: 64,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('📍', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text('Deliver to',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.primary)),
                ]),
                const Text('Kozhikode, Kerala',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: AppColors.primarySurface,
                  radius: 20,
                  child: Text(
                    (auth.userName?.isNotEmpty == true
                        ? auth.userName![0].toUpperCase() : 'U'),
                    style: const TextStyle(color: AppColors.primary,
                        fontWeight: FontWeight.w700, fontFamily: 'Poppins'),
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: GestureDetector(
                  onTap: () => context.go(AppRoutes.search),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(children: [
                      const Icon(Icons.search, color: AppColors.textHint, size: 20),
                      const SizedBox(width: 10),
                      Text(l.searchHint,
                          style: const TextStyle(color: AppColors.textHint,
                              fontFamily: 'Poppins', fontSize: 14)),
                    ]),
                  ),
                ),
              ),
            ),
          ),

          // Hero banner
          SliverToBoxAdapter(child: _HeroBanner()),

          // Categories
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Text(l.categories, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverToBoxAdapter(child: _CategoryRow()),

          // Popular
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Row(children: [
                Text(l.popular, style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.go(AppRoutes.search),
                  child: Text(l.seeAll,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: AppColors.primary)),
                ),
              ]),
            ),
          ),
          popular.when(
            loading: () => const SliverToBoxAdapter(child: ShimmerLoader()),
            error:   (e, _) => SliverToBoxAdapter(child: _Err('$e')),
            data: (items) => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => FoodCard(item: items[i]),
                  childCount: items.length > 6 ? 6 : items.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: 0.75,
                  crossAxisSpacing: 12, mainAxisSpacing: 12,
                ),
              ),
            ),
          ),

          // Near you horizontal
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Text(l.nearYou, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverToBoxAdapter(
            child: nearYou.when(
              loading: () => const ShimmerLoader(horizontal: true),
              error:   (e, _) => _Err('$e'),
              data: (items) => SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length > 8 ? 8 : items.length,
                  itemBuilder: (_, i) => FoodCard(item: items[i], horizontal: true),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ── Hero Banner ───────────────────────────────────────────────────
class _HeroBanner extends StatefulWidget {
  @override State<_HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<_HeroBanner> {
  final _ctrl = PageController();
  int _idx = 0;

  static const _banners = [
    ('🍕', 'Pizza Fiesta!', 'Up to 40% off on all pizzas', [Color(0xFFFF6B35), Color(0xFFFF8C5A)]),
    ('🍔', 'Burger Mania', 'Buy 1 Get 1 FREE today', [Color(0xFF2ECC71), Color(0xFF27AE60)]),
    ('🥤', 'Free Drink!', 'On orders above ₹299', [Color(0xFF6C63FF), Color(0xFF5A52D5)]),
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      while (mounted) {
        await Future.delayed(const Duration(seconds: 4));
        if (!mounted) break;
        final next = (_idx + 1) % _banners.length;
        setState(() => _idx = next);
        if (_ctrl.hasClients) _ctrl.animateToPage(next,
            duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PageView.builder(
              controller: _ctrl,
              onPageChanged: (i) => setState(() => _idx = i),
              itemCount: _banners.length,
              itemBuilder: (_, i) {
                final b = _banners[i];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [b.$4[0], b.$4[1]],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Row(children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('LIMITED OFFER',
                              style: TextStyle(color: Colors.white, fontSize: 9,
                                  fontWeight: FontWeight.w700, letterSpacing: 0.8, fontFamily: 'Poppins')),
                        ),
                        const SizedBox(height: 6),
                        Text(b.$2, style: const TextStyle(color: Colors.white,
                            fontSize: 20, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                        const SizedBox(height: 4),
                        Text(b.$3, style: TextStyle(color: Colors.white.withOpacity(0.85),
                            fontSize: 12, fontFamily: 'Poppins')),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Text('Order Now',
                              style: TextStyle(color: AppColors.primary,
                                  fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                        ),
                      ],
                    )),
                    Text(b.$1, style: const TextStyle(fontSize: 64)),
                  ]),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_banners.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _idx == i ? 18 : 6, height: 6,
              decoration: BoxDecoration(
                color: _idx == i ? AppColors.primary : AppColors.textHint,
                borderRadius: BorderRadius.circular(3),
              ),
            )),
          ),
        ],
      ),
    );
  }
}

// ── Category Row ──────────────────────────────────────────────────
class _CategoryRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cats = FoodApiEndpoints.categories.keys.toList();
    return SizedBox(
      height: 96,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cats.length,
        itemBuilder: (_, i) {
          final cat = cats[i];
          final icon   = FoodApiEndpoints.categoryIcons[cat]!;
          final bg     = FoodApiEndpoints.categoryColors[cat] ?? AppColors.surfaceVariant;
          final fg     = FoodApiEndpoints.categoryIconColors[cat] ?? AppColors.primary;
          return GestureDetector(
            onTap: () => context.push('${AppRoutes.category}/$cat'),
            child: Container(
              width: 72, margin: const EdgeInsets.only(right: 10),
              child: Column(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
                    child: Icon(icon, color: fg, size: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(cat, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins', color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Err extends ConsumerWidget {
  final String msg;
  const _Err(this.msg);
  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.textHint),
          const SizedBox(height: 8),
          Text(msg, style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () => ref.refresh(allFoodsProvider),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Try Again'),
          ),
        ],
      ),
    ),
  );
}
