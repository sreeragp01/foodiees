import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foodiees/core/constants/food_api_endpoints.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';
import 'package:foodiees/features/food/data/repositories/food_repository.dart';


// All foods
final allFoodsProvider = FutureProvider<List<FoodItem>>((ref) async {
  final repo = ref.watch(foodRepositoryProvider);
  final result = await repo.getAllFoods();
  return result.fold((l) => throw l, (r) => r);
});

// By category
final categoryFoodsProvider =
    FutureProvider.family<List<FoodItem>, String>((ref, category) async {
  final repo = ref.watch(foodRepositoryProvider);
  final url = FoodApiEndpoints.categories[category] ?? '';
  final result = await repo.getFoodsByCategory(url, category);
  return result.fold((l) => throw l, (r) => r);
});

// Paginated
final paginatedFoodsProvider =
    FutureProvider.family<List<FoodItem>, int>((ref, page) async {
  final repo = ref.watch(foodRepositoryProvider);
  final result = await repo.getPaginatedFoods(page);
  return result.fold((l) => throw l, (r) => r);
});

// Search
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider.family<List<FoodItem>, String>((ref, query) async {
  if (query.trim().isEmpty) return [];
  final repo = ref.watch(foodRepositoryProvider);
  final result = await repo.searchFoods(query);
  return result.fold((l) => throw l, (r) => r);
});

// Selected category
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Popular items (top rated from all foods)
final popularFoodsProvider = Provider<AsyncValue<List<FoodItem>>>((ref) {
  return ref.watch(allFoodsProvider).whenData(
    (items) {
      final sorted = List<FoodItem>.from(items)
        ..sort((a, b) => b.rating.compareTo(a.rating));
      return sorted.take(10).toList();
    },
  );
});

// Near you (random subset)
final nearYouFoodsProvider = Provider<AsyncValue<List<FoodItem>>>((ref) {
  return ref.watch(allFoodsProvider).whenData(
    (items) {
      final shuffled = List<FoodItem>.from(items)..shuffle();
      return shuffled.take(8).toList();
    },
  );
});
