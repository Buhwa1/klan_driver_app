
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/storage/dashboard_cache.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage secureStorage;
  final DashboardCache dashboardCache;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
    required this.dashboardCache,
  });

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    final tokens = await remoteDataSource.login(
      username: username,
      password: password,
    );

    await secureStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } finally {
      try {
        await secureStorage.deleteTokens();
      } finally {
        await dashboardCache.clear();
      }
    }
  }

  @override
  Future<bool> hasStoredSession() {
    return secureStorage.hasTokens();
  }
}
