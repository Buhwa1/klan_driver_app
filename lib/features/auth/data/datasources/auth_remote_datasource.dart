import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';

class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource(this.dio);

  Future<AuthTokens> login({
    required String username,
    required String password,
  }) async {
    final response = await dio.post(
      '/auth/login',
      data: {
        'username': username,
        'password': password,
      },
      options: Options(
        extra: {'requiresAuth': false},
      ),
    );

    return AuthTokens.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<AuthTokens> refreshToken(String refreshToken) async {
    final response = await dio.post(
      '/auth/refresh',
      data: {
        'refresh_token': refreshToken,
      },
      options: Options(
        extra: {'requiresAuth': false},
      ),
    );

    return AuthTokens.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<void> logout() async {
    await dio.post('/auth/logout');
  }
}
