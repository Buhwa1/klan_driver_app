import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/secure_storage.dart';
import 'dio_client.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Bumped when the server rejects the session.
final sessionExpiredProvider = StateProvider<int>((ref) => 0);

final dioClientProvider = Provider<DioClient>((ref) {
  final client = DioClient(
    ref.watch(secureStorageProvider),
    onSessionExpired: () =>
        ref.read(sessionExpiredProvider.notifier).state++,
  );

  ref.onDispose(client.dispose);

  return client;
});

final dioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).dio;
});
