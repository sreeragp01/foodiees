import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/app_constants.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  dio.options = BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  );
  dio.interceptors.add(PrettyDioLogger(
    requestHeader: false, requestBody: false,
    responseBody: true, error: true, compact: true,
  ));
  return dio;
});

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  const NetworkException({required this.message, this.statusCode});

  factory NetworkException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection.');
      case DioExceptionType.badResponse:
        return NetworkException(
          message: e.response?.data?['message'] ?? 'Something went wrong.',
          statusCode: e.response?.statusCode,
        );
      default:
        return const NetworkException(message: 'An unexpected error occurred.');
    }
  }
  @override
  String toString() => message;
}
