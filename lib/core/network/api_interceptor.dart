import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_storage.dart';

class ApiInterceptor extends Interceptor {
  final SecureStorageService secureStorage;

  ApiInterceptor(this.secureStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final requiresAuth = options.extra['requiresAuth'] != false;

      if (requiresAuth) {
        final token = await secureStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      }

      if (kDebugMode) {
        debugPrint(
          '[API REQUEST] ${options.method} ${options.uri}',
        );
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[API RESPONSE] ${response.statusCode} '
        '${response.requestOptions.path}',
      );
    }

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[API ERROR] ${err.type} ${err.message}',
      );
    }

    handler.next(err);
  }
}
