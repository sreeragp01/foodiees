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
  FoodRepositoryImpl(this._dio);

  List<FoodItem> _parse(dynamic data, String category) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => FoodItem.fromJson(e, category: category))
          .toList();
    }
    if (data is Map<String, dynamic>) {
      // Some endpoints wrap in a key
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
    try {
      final results = <FoodItem>[];
      for (final entry in FoodApiEndpoints.categories.entries) {
        try {
          final res = await _dio.get(entry.value);
          results.addAll(_parse(res.data, entry.key));
        } catch (_) {}
      }
      return Right(results);
    } on DioException catch (e) {
      return Left(NetworkException.fromDioException(e));
    }
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> getFoodsByCategory(
      String url, String category) async {
    try {
      final res = await _dio.get(url);
      return Right(_parse(res.data, category));
    } on DioException catch (e) {
      return Left(NetworkException.fromDioException(e));
    }
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> searchFoods(String query) async {
    try {
      final results = <FoodItem>[];
      final q = query.toLowerCase();
      for (final entry in FoodApiEndpoints.categories.entries) {
        try {
          final res = await _dio.get(entry.value);
          final items = _parse(res.data, entry.key);
          results.addAll(items.where((f) =>
              f.name.toLowerCase().contains(q) ||
              f.description.toLowerCase().contains(q) ||
              f.category.toLowerCase().contains(q)));
        } catch (_) {}
      }
      return Right(results);
    } on DioException catch (e) {
      return Left(NetworkException.fromDioException(e));
    }
  }

  @override
  Future<Either<NetworkException, List<FoodItem>>> getPaginatedFoods(int page) async {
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
