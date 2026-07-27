import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_theme.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';
import '../../features/cart/presentation/providers/cart_provider.dart';
import '../../features/wishlist/presentation/screens/wishlist_screen.dart';

class FoodCard extends ConsumerWidget {
  final FoodItem item;
  final bool horizontal;
  const FoodCard({super.key, required this.item, this.horizontal = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);
    final isWished = wishlist.any((f) => f.id == item.id);

    if (horizontal) {
      return _HorizontalCard(item: item);
    }

    return GestureDetector(
      onTap: () => context.push('${AppRoutes.foodDetail}/${item.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(color: AppColors.cardShadow,
                blurRadius: 8, offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: CachedNetworkImage(
                    imageUrl: item.image,
                    width: double.infinity, fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: AppColors.surfaceVariant,
                      child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2))),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.surfaceVariant,
                      child: Center(child: Text(_emoji(item.category),
                          style: const TextStyle(fontSize: 40))),
                    ),
                  ),
                ),
                // Wishlist button
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: () => ref.read(wishlistProvider.notifier).toggle(item),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle,
                        boxShadow: [BoxShadow(
                            color: Colors.black.withOpacity(0.1), blurRadius: 4)]),
                      child: Icon(
                        isWished ? Icons.favorite : Icons.favorite_outline,
                        size: 16,
                        color: isWished ? AppColors.error : AppColors.textHint,
                      ),
                    ),
                  ),
                ),
                // Veg indicator
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                          color: item.isVeg ? AppColors.success : AppColors.error,
                          width: 1.5),
                    ),
                    child: Center(child: Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isVeg ? AppColors.success : AppColors.error,
                      ),
                    )),
                  ),
                ),
              ]),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Row(children: [
                      const Icon(Icons.star, size: 11, color: AppColors.star),
                      const SizedBox(width: 2),
                      Text(item.rating.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(width: 4),
                      const Icon(Icons.access_time, size: 11, color: AppColors.textHint),
                      const SizedBox(width: 2),
                      Text('${item.prepTimeMinutes} min',
                          style: Theme.of(context).textTheme.labelSmall),
                    ]),
                    const Spacer(),
                    Row(children: [
                      Text('₹${item.price.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: AppColors.primary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          ref.read(cartProvider.notifier).addItem(item);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('${item.name} added!'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.success,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ));
                        },
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 16),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _emoji(String cat) {
    const map = {
      'BBQs': '🔥', 'Breads': '🍞', 'Burgers': '🍔', 'Desserts': '🍰',
      'Drinks': '🥤', 'Fried Chicken': '🍗', 'Pizzas': '🍕',
      'Pork': '🥩', 'Sandwiches': '🥪', 'Sausages': '🌭', 'Steaks': '🥩',
    };
    return map[cat] ?? '🍴';
  }
}

class _HorizontalCard extends ConsumerWidget {
  final FoodItem item;
  const _HorizontalCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => context.push('${AppRoutes.foodDetail}/${item.id}'),
      child: Container(
        width: 150, margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: CachedNetworkImage(
                imageUrl: item.image, height: 110,
                width: double.infinity, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  height: 110, color: AppColors.surfaceVariant,
                  child: Center(child: Text(
                    _emoji(item.category),
                    style: const TextStyle(fontSize: 36),
                  )),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name,
                    style: Theme.of(context).textTheme.labelMedium,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('₹${item.price.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: AppColors.primary)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  String _emoji(String cat) {
    const map = {
      'BBQs': '🔥', 'Breads': '🍞', 'Burgers': '🍔', 'Desserts': '🍰',
      'Drinks': '🥤', 'Fried Chicken': '🍗', 'Pizzas': '🍕',
      'Pork': '🥩', 'Sandwiches': '🥪', 'Sausages': '🌭', 'Steaks': '🥩',
    };
    return map[cat] ?? '🍴';
  }
}
