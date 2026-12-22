import '../../../core/network/api_client.dart';

class AdminDashboardRepository {
  final ApiClient api;

  AdminDashboardRepository(this.api);

  Future<Map<String, dynamic>> getStatistics() {
    return api.get('/api/admin/dashboard/statistics');
  }
}
