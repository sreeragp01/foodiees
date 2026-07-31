import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/food_api_endpoints.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';

abstract class FoodRepository {
  Future<Either<NetworkException, List<FoodItem>>> getAllFoods();
  Future<Either<NetworkException, List<FoodItem>>> getFoodsByCategory(String url, String category);
  Future<Either<NetworkException, List<FoodItem>>> searchFoods(String query);
  Future<Either<NetworkException, List<FoodItem>>> getPaginatedFoods(int page);
}

class FoodRepositoryImpl implements FoodRepository {
  final Dio _dio;
  List<FoodItem> _cachedFoods = [];

  FoodRepositoryImpl(this._dio);

  String _normalizeCategoryName(String key) {
    const categoryMap = {
      'bbqs': 'BBQs',
      'breads': 'Breads',
      'burgers': 'Burgers',
      'desserts': 'Desserts',
      'drinks': 'Drinks',
      'fried-chicken': 'Fried Chicken',
      'pizzas': 'Pizzas',
      'pork': 'Pork',
      'sandwiches': 'Sandwiches',
      'sausages': 'Sausages',
      'steaks': 'Steaks',
    };
    return categoryMap[key.toLowerCase()] ?? key;
  }

  List<FoodItem> _parse(dynamic data, String category) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => FoodItem.fromJson(e, category: category))
          .toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in ['data', 'items', 'results', 'foods']) {
        if (data[key] is List) {
          return (data[key] as List)
              .whereType<Map<String, dynamic>>()
              .map((e) => FoodItem.fromJson(e, category: category))
              .toList();
        }
      }
    }
    return [];
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> getAllFoods() async {
    if (_cachedFoods.isNotEmpty) {
      return Right(_cachedFoods);
    }

    // 1. Primary: Fetch single /all endpoint (1 request instead of 11 sequential requests)
    try {
      final res = await _dio.get(FoodApiEndpoints.all);
      if (res.data is Map<String, dynamic>) {
        final Map<String, dynamic> mapData = res.data;
        final list = <FoodItem>[];
        mapData.forEach((key, value) {
          final catName = _normalizeCategoryName(key);
          list.addAll(_parse(value, catName));
        });
        if (list.isNotEmpty) {
          _cachedFoods = list;
          return Right(_cachedFoods);
        }
      }
    } catch (_) {}

    // 2. Secondary: Parallel fetch for category endpoints using Future.wait
    try {
      final futures = FoodApiEndpoints.categories.entries.map((entry) async {
        try {
          final res = await _dio.get(entry.value);
          return _parse(res.data, entry.key);
        } catch (_) {
          return <FoodItem>[];
        }
      });
      final results = await Future.wait(futures);
      final list = results.expand((x) => x).toList();

      if (list.isNotEmpty) {
        _cachedFoods = list;
        return Right(_cachedFoods);
      }
    } on DioException catch (e) {
      if (_cachedFoods.isNotEmpty) return Right(_cachedFoods);
      return Left(NetworkException.fromDioException(e));
    } catch (e) {
      if (_cachedFoods.isNotEmpty) return Right(_cachedFoods);
      return const Left(NetworkException(message: 'Failed to load food items. Please check network.'));
    }

    return const Left(NetworkException(message: 'No internet connection. Please try again.'));
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> getFoodsByCategory(
      String url, String category) async {
    if (_cachedFoods.isNotEmpty) {
      final filtered = _cachedFoods
          .where((f) => f.category.toLowerCase() == category.toLowerCase())
          .toList();
      if (filtered.isNotEmpty) return Right(filtered);
    }

    try {
      final res = await _dio.get(url);
      final items = _parse(res.data, category);
      return Right(items);
    } on DioException catch (e) {
      return Left(NetworkException.fromDioException(e));
    }
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> searchFoods(String query) async {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return const Right([]);

    if (_cachedFoods.isEmpty) {
      final result = await getAllFoods();
      result.fold((l) => null, (r) => null);
    }

    if (_cachedFoods.isNotEmpty) {
      final matches = _cachedFoods.where((f) =>
          f.name.toLowerCase().contains(q) ||
          f.description.toLowerCase().contains(q) ||
          f.category.toLowerCase().contains(q)).toList();
      return Right(matches);
    }

    return const Right([]);
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> getPaginatedFoods(int page) async {
    if (_cachedFoods.isNotEmpty) {
      const pageSize = 10;
      final startIndex = (page - 1) * pageSize;
      if (startIndex < _cachedFoods.length) {
        final endIndex = (startIndex + pageSize).clamp(0, _cachedFoods.length);
        return Right(_cachedFoods.sublist(startIndex, endIndex));
      }
    }

    try {
      final res = await _dio.get('${FoodApiEndpoints.pagination}$page');
      return Right(_parse(res.data, ''));
    } on DioException catch (e) {
      return Left(NetworkException.fromDioException(e));
    }
  }
}

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  return FoodRepositoryImpl(ref.watch(dioProvider));
});
