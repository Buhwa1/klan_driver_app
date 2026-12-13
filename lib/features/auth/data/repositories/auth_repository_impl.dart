import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/storage/secure_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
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
      // Always clear local credentials, even if the network is unavailable.
      await secureStorage.deleteTokens();
    }
  }

  @override
  Future<bool> hasStoredSession() {
    return secureStorage.hasTokens();
  }
}
