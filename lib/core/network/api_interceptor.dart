import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../storage/token_storage.dart';

class ApiInterceptor extends Interceptor {
  final TokenStorage secureStorage;
  final Dio dio;
  final Dio refreshDio;

  final void Function()? onSessionExpired;

  // Shared by all requests that receive 401 at the same time.
  Future<String?>? _refreshFuture;

  ApiInterceptor({
    required this.secureStorage,
    required this.dio,
    required this.refreshDio,
    this.onSessionExpired,
  });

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
        debugPrint('[API REQUEST] ${options.method} ${options.uri}');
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
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      debugPrint('[API ERROR] ${err.type} ${err.message}');
    }

    final request = err.requestOptions;

    final requiresAuth = request.extra['requiresAuth'] != false;
    final alreadyRetried = request.extra['authRetry'] == true;

    if (err.response?.statusCode != 401 || !requiresAuth || alreadyRetried) {
      handler.next(err);
      return;
    }

    try {
      final failedAuthorization = request.headers['Authorization'] as String?;

      final failedAccessToken =
          failedAuthorization?.startsWith('Bearer ') == true
              ? failedAuthorization!.substring(7)
              : null;

      final newAccessToken = await _refreshAccessToken(failedAccessToken);

      if (newAccessToken == null) {
        handler.next(err);
        return;
      }

      // Mark the request so it cannot enter another refresh cycle.
      request.extra['authRetry'] = true;
      request.headers['Authorization'] = 'Bearer $newAccessToken';

      if (kDebugMode) {
        debugPrint('[AUTH] Retrying request with refreshed token');
      }

      final response = await dio.fetch<dynamic>(request);

      handler.resolve(response);
    } on DioException catch (refreshError) {
      if (kDebugMode) {
        debugPrint('[AUTH] Retry failed: ${refreshError.message}');
      }

      // A timeout or 5xx here must reach the cache fallback, not look like 401.
      handler.next(refreshError);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[AUTH] Refresh failed: $error');
      }

      handler.next(err);
    }
  }

  Future<String?> _refreshAccessToken(String? failedAccessToken) async {
    // Reuse an existing refresh operation if one is already running.
    final currentAccessToken = await secureStorage.getAccessToken();

// Another request may already have refreshed this token.
    if (currentAccessToken != null &&
        currentAccessToken.isNotEmpty &&
        currentAccessToken != failedAccessToken) {
      return currentAccessToken;
    }
    final existingRefresh = _refreshFuture;

    if (existingRefresh != null) {
      return existingRefresh;
    }

    final refreshOperation = _performRefresh();
    _refreshFuture = refreshOperation;

    try {
      return await refreshOperation;
    } finally {
      if (identical(_refreshFuture, refreshOperation)) {
        _refreshFuture = null;
      }
    }
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await secureStorage.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      await secureStorage.deleteTokens();
      onSessionExpired?.call();
      return null;
    }

    try {
      final response = await refreshDio.post(
        '/auth/refresh',
        data: {
          'refresh_token': refreshToken,
        },
      );

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid refresh response.');
      }

      final accessToken = data['access_token'];
      final newRefreshToken = data['refresh_token'];

      if (accessToken is! String ||
          accessToken.isEmpty ||
          newRefreshToken is! String ||
          newRefreshToken.isEmpty) {
        throw const FormatException('Missing refreshed tokens.');
      }

      // Persist the rotated pair before retrying the original request.
      await secureStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );

      if (kDebugMode) {
        debugPrint('[AUTH] Tokens refreshed successfully');
      }

      return accessToken;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;

      // Clear credentials only when the server definitively rejects
      // the refresh session. Preserve them for network errors,
      // rate limits and temporary server failures.
      if (statusCode == 401 || statusCode == 403) {
        await secureStorage.deleteTokens();
        onSessionExpired?.call();
      }

      rethrow;
    }
  }
}
