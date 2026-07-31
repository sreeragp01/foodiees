// ═══════════════════════════════════════════════════════════════════
// category_screen.dart
// ═══════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/food_api_endpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../../presentation/providers/food_providers.dart';
import '../../../../shared/widgets/food_card.dart';
import '../../../../shared/widgets/shimmer_loader.dart';

class CategoryScreen extends ConsumerWidget {
  final String category;
  const CategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon    = FoodApiEndpoints.categoryIcons[category] ?? Icons.restaurant;
    final fg      = FoodApiEndpoints.categoryIconColors[category] ?? AppColors.primary;
    final foods   = ref.watch(categoryFoodsProvider(category));

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(width: 8),
          Text(category),
        ]),
      ),
      body: foods.when(
        loading: () => const ShimmerLoader(),
        error:   (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textHint),
                const SizedBox(height: 12),
                Text(e.toString(), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => ref.refresh(categoryFoodsProvider(category)),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) return const Center(child: Text('No items found'));
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.75,
              crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: items.length,
            itemBuilder: (_, i) => FoodCard(item: items[i]),
          );
        },
      ),
    );
  }
}
