import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';
import 'dio_client.dart';

// Secure storage dependency
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

// Configured Dio client
final dioClientProvider = Provider<DioClient>((ref) {
  final client = DioClient(
    ref.watch(secureStorageProvider),
  );

  ref.onDispose(() {
    client.dio.close(force: true);
  });

  return client;
});

// Expose the configured Dio instance
final dioProvider = Provider<Dio>((ref) {
  return ref.watch(dioClientProvider).dio;
});
