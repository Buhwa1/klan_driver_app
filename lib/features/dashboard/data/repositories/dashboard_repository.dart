import '../datasources/dashboard_remote_datasource.dart';
import '../models/dashboard_models.dart';

class DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;

  DashboardRepository(this.remoteDataSource);

  Future<DriverResponse> getDriver() {
    return remoteDataSource.getDriver();
  }

  Future<PerformanceResponse> getPerformance() {
    return remoteDataSource.getPerformance();
  }

  Future<RecordsResponse> getRecords({
    required String area,
    int page = 1,
    int pageSize = 10,
  }) {
    return remoteDataSource.getRecords(
      area: area,
      page: page,
      pageSize: pageSize,
    );
  }
}