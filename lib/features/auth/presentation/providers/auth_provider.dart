import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/network_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';


final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    secureStorage: ref.watch(secureStorageProvider),
    dashboardCache: ref.watch(dashboardCacheProvider),
  );
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<bool>>((ref) {
  final controller = AuthController(ref.watch(authRepositoryProvider));
  controller.initialize();
  ref.listen(sessionExpiredProvider, (_, __) => controller.expire());
  return controller;
});

class AuthController extends StateNotifier<AsyncValue<bool>> {
  final AuthRepository repository;

  AuthController(this.repository) : super(const AsyncLoading());

  Future<void> initialize() async {
    try {
      final hasSession = await repository.hasStoredSession();
      state = AsyncData(hasSession);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  void expire() => state = const AsyncData(false);

  Future<void> login({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      await repository.login(
        username: username,
        password: password,
      );

      state = const AsyncData(true);
    } catch (error, stackTrace) {
      final exception =
          error is DioException ? AppException.fromDio(error) : error;

      state = AsyncError(exception, stackTrace);
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading();

    try {
      await repository.logout();
      state = const AsyncData(false);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
