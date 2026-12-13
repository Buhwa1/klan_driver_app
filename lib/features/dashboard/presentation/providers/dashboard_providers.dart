
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/storage/dashboard_cache.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/models/dashboard_models.dart';

final dashboardCacheProvider = Provider<DashboardCache>((ref) {
  return DashboardCache();
});

final dashboardRemoteDataSourceProvider =
    Provider<DashboardRemoteDataSource>((ref) {
  return DashboardRemoteDataSource(
    dio: ref.watch(dioProvider),
    cache: ref.watch(dashboardCacheProvider),
  );
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(
    ref.watch(dashboardRemoteDataSourceProvider),
  );
});

final driverProvider = FutureProvider.autoDispose<DriverResponse>((ref) {
  return ref.watch(dashboardRepositoryProvider).getDriver();
});

final performanceProvider = FutureProvider.autoDispose<PerformanceResponse>((ref) {
  return ref.watch(dashboardRepositoryProvider).getPerformance();
});



final connectivityProvider =
    StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

final recordsProvider = FutureProvider.autoDispose.family<
    RecordsResponse,
    ({String area, int page})>((ref, params) {
  return ref.watch(dashboardRepositoryProvider).getRecords(
        area: params.area,
        page: params.page,
        pageSize: 10,
      );
});

final dashboardLastSyncedProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final cache = ref.watch(dashboardCacheProvider);

  final timestamps = await Future.wait([
    cache.lastModified('driver'),
    cache.lastModified('performance'),
  ]);

  final available = timestamps.whereType<DateTime>().toList();

  if (available.isEmpty) return null;

  available.sort((a, b) => b.compareTo(a));
  return available.first;
});
