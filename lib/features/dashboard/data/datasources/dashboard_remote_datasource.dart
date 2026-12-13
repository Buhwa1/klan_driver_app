import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/storage/dashboard_cache.dart';
import '../models/dashboard_models.dart';

class DashboardRemoteDataSource {
  final Dio dio;
  final DashboardCache cache;

  DashboardRemoteDataSource({
    required this.dio,
    required this.cache,
  });

  bool _shouldUseCache(Object error) {
    if (error is! DioException) return false;

    final statusCode = error.response?.statusCode;

    if (statusCode == 429 || (statusCode != null && statusCode >= 500)) {
      return true;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;

      case DioExceptionType.unknown:
        return error.error is SocketException;

      default:
        return false;
    }
  }

  Future<DriverResponse> getDriver() async {
    try {
      final response = await dio.get('/me');
      final data = Map<String, dynamic>.from(response.data);

      await cache.save('driver', data);

      return DriverResponse.fromJson(data);
    } catch (error) {
      if (!_shouldUseCache(error)) rethrow;

      final cached = await cache.read('driver');

      if (cached != null) {
        return DriverResponse.fromJson(cached);
      }

      rethrow;
    }
  }

  Future<PerformanceResponse> getPerformance() async {
    try {
      final response = await dio.get('/me/performance');
      final data = Map<String, dynamic>.from(response.data);

      await cache.save('performance', data);

      return PerformanceResponse.fromJson(data);
    } catch (error) {
      if (!_shouldUseCache(error)) rethrow;

      final cached = await cache.read('performance');

      if (cached != null) {
        return PerformanceResponse.fromJson(cached);
      }

      rethrow;
    }
  }

  Future<RecordsResponse> getRecords({
    required String area,
    int page = 1,
    int pageSize = 10,
  }) async {
    final cacheKey = 'records_${area}_$page';

    try {
      final response = await dio.get(
        '/me/$area/records',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
        },
      );

      final data = Map<String, dynamic>.from(response.data);
      await cache.save(cacheKey, data);

      return RecordsResponse.fromJson(data);
    } catch (error) {
      if (!_shouldUseCache(error)) rethrow;

      final cached = await cache.read(cacheKey);

      if (cached != null) {
        return RecordsResponse.fromJson(cached);
      }

      rethrow;
    }
  }
}
