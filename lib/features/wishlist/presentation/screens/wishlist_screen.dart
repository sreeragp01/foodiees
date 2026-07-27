import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

// Wishlist state — persisted in memory (can hook to SharedPrefs)
final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, List<FoodItem>>(
        (ref) => WishlistNotifier());

class WishlistNotifier extends StateNotifier<List<FoodItem>> {
  WishlistNotifier() : super([]);

  void toggle(FoodItem item) {
    if (state.any((f) => f.id == item.id)) {
      state = state.where((f) => f.id != item.id).toList();
    } else {
      state = [...state, item];
    }
  }

  bool contains(String id) => state.any((f) => f.id == id);
}

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l        = AppLocalizations.of(context);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(title: Text('${l.wishlist} (${wishlist.length})')),
      body: wishlist.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💝', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(l.emptyWishlist,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(l.emptyWishlistSub,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.home),
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(200, 48)),
                    child: const Text('Explore Food'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wishlist.length,
              itemBuilder: (context, i) {
                final item = wishlist[i];
                return Dismissible(
                  key: Key('wish_${item.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) =>
                      ref.read(wishlistProvider.notifier).toggle(item),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.delete_outline,
                        color: AppColors.error),
                  ),
                  child: GestureDetector(
                    onTap: () => context
                        .push('${AppRoutes.foodDetail}/${item.id}'),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness ==
                                Brightness.dark
                            ? AppColors.darkSurface
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(children: [
                        // Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: item.image,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              width: 80,
                              height: 80,
                              color: AppColors.surfaceVariant,
                              child: const Center(
                                  child: Text('🍴',
                                      style:
                                          TextStyle(fontSize: 32))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Info
                        Expanded(
                          child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius:
                                        BorderRadius.circular(4),
                                  ),
                                  child: Text(item.category,
                                      style: const TextStyle(
                                          fontSize: 8,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                          fontFamily: 'Poppins')),
                                ),
                                const SizedBox(height: 4),
                                Text(item.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                Row(children: [
                                  const Icon(Icons.star,
                                      size: 11, color: AppColors.star),
                                  const SizedBox(width: 2),
                                  Text(
                                      '${item.rating.toStringAsFixed(1)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.access_time,
                                      size: 11,
                                      color: AppColors.textHint),
                                  const SizedBox(width: 2),
                                  Text('${item.prepTimeMinutes} min',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall),
                                ]),
                                const SizedBox(height: 8),
                                Row(children: [
                                  Text(
                                      '₹${item.price.toStringAsFixed(0)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              color: AppColors.primary)),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      ref
                                          .read(cartProvider.notifier)
                                          .addItem(item);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                        content: const Text(
                                            'Added to cart! 🛒'),
                                        backgroundColor:
                                            AppColors.success,
                                        behavior:
                                            SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(
                                                    10)),
                                        duration:
                                            const Duration(seconds: 1),
                                      ));
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: const Text('Add',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              fontFamily: 'Poppins')),
                                    ),
                                  ),
                                ]),
                              ]),
                        ),
                        // Remove
                        GestureDetector(
                          onTap: () => ref
                              .read(wishlistProvider.notifier)
                              .toggle(item),
                          child: const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(Icons.favorite,
                                color: AppColors.error, size: 20),
                          ),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
