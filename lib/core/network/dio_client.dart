import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'api_interceptor.dart';

class DioClient {
  final TokenStorage secureStorage;

  DioClient(this.secureStorage, {void Function()? onSessionExpired}) {
    // Main client: normal authenticated API requests.
    _dio = Dio(_baseOptions());

    // Separate client: refresh requests only.
    // It deliberately has no ApiInterceptor.
    _refreshDio = Dio(_baseOptions());

    _dio.interceptors.add(
      ApiInterceptor(
        secureStorage: secureStorage,
        dio: _dio,
        refreshDio: _refreshDio,
        onSessionExpired: onSessionExpired,
      ),
    );
  }

  late final Dio _dio;
  late final Dio _refreshDio;

  BaseOptions _baseOptions() {
    return BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectionTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );
  }

  Dio get dio => _dio;

  void dispose() {
    _dio.close(force: true);
    _refreshDio.close(force: true);
  }
}
