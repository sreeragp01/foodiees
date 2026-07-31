import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foodiees/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../presentation/providers/food_providers.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  final String foodId;
  const FoodDetailScreen({super.key, required this.foodId});
  @override ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  int _qty = 1;
  String? _instructions;

  @override
  Widget build(BuildContext context) {
    final l        = AppLocalizations.of(context);
    final allAsync = ref.watch(allFoodsProvider);

    return allAsync.when(
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error:   (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text(
                  e.toString(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => ref.refresh(allFoodsProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (foods) {
        if (foods.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Details')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🍱', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  const Text('No products available right now.'),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => ref.refresh(allFoodsProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            ),
          );
        }
        final item = foods.firstWhere((f) => f.id == widget.foodId,
            orElse: () => foods.first);
        return _buildDetail(context, item, l);
      },
    );
  }

  Widget _buildDetail(BuildContext context, FoodItem item, AppLocalizations l) {
    final isWished  = ref.watch(wishlistProvider).any((f) => f.id == item.id);
    final cart      = ref.watch(cartProvider);
    final inCart    = cart.items.where((i) => i.food.id == item.id).fold(0, (s, i) => s + i.quantity);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300, pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(margin: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20)),
            ),
            actions: [
              GestureDetector(
                onTap: () => ref.read(wishlistProvider.notifier).toggle(item),
                child: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(isWished ? Icons.favorite : Icons.favorite_outline,
                      color: isWished ? AppColors.error : AppColors.textPrimary, size: 20)),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: item.image, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.surfaceVariant,
                  child: Center(child: Text(_emoji(item.category),
                      style: const TextStyle(fontSize: 80))),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Category + prep
                Row(children: [
                  _Pill(item.category, AppColors.primarySurface, AppColors.primary),
                  const SizedBox(width: 8),
                  _Pill('${item.prepTimeMinutes} ${l.mins}', AppColors.secondaryLight, AppColors.success),
                  const SizedBox(width: 8),
                  _Pill(item.isVeg ? l.veg : l.nonVeg,
                      item.isVeg ? AppColors.secondaryLight : AppColors.errorLight,
                      item.isVeg ? AppColors.success : AppColors.error),
                ]),
                const SizedBox(height: 12),

                // Name + price
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(item.name, style: Theme.of(context).textTheme.headlineSmall)),
                  Text('₹${item.price.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),

                // Rating
                Row(children: [
                  RatingBarIndicator(
                    rating: item.rating, itemCount: 5, itemSize: 16,
                    itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.star),
                  ),
                  const SizedBox(width: 8),
                  Text('${item.rating.toStringAsFixed(1)} (${item.reviews} ${l.reviews})',
                      style: Theme.of(context).textTheme.bodySmall),
                ]),
                const SizedBox(height: 16),

                // Description
                Text(l.description, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(item.description,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary, height: 1.7)),
                const SizedBox(height: 20),

                // Special instructions
                Text(l.specialInstructions, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                TextField(
                  maxLines: 2,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  decoration: InputDecoration(hintText: l.addInstructions),
                  onChanged: (v) => _instructions = v,
                ),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface : AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Row(children: [
          // Qty
          Container(
            decoration: BoxDecoration(color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              _QBtn(Icons.remove, () => setState(() { if (_qty > 1) _qty--; })),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('$_qty', style: const TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w700, fontFamily: 'Poppins'))),
              _QBtn(Icons.add, () => setState(() => _qty++)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                ref.read(cartProvider.notifier).addItem(item, qty: _qty);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: const Text('Added to cart! 🛒'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  action: SnackBarAction(label: 'View Cart', textColor: Colors.white,
                      onPressed: () => context.go(AppRoutes.cart)),
                ));
              },
              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
              label: Text(inCart > 0 ? '${l.addToCart} ($inCart in cart)' : l.addToCart),
            ),
          ),
        ]),
      ),
    );
  }

  String _emoji(String cat) {
    const m = {'BBQs':'🔥','Breads':'🍞','Burgers':'🍔','Desserts':'🍰','Drinks':'🥤',
      'Fried Chicken':'🍗','Pizzas':'🍕','Pork':'🥩','Sandwiches':'🥪','Sausages':'🌭','Steaks':'🥩'};
    return m[cat] ?? '🍴';
  }
}

class _Pill extends StatelessWidget {
  final String label; final Color bg, fg;
  const _Pill(this.label, this.bg, this.fg);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
        fontFamily: 'Poppins', color: fg)),
  );
}

class _QBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _QBtn(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap,
    child: Container(width: 40, height: 44,
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 18)));
}
