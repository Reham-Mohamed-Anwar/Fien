import '../../../core/network/api_client.dart';

class AdminAuthRepository {
  final ApiClient api;

  AdminAuthRepository(this.api);

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return api.post('/api/admin/auth/login', body: {
      'email': email.trim(),
      'password': password,
    });
  }

  Future<Map<String, dynamic>> me() {
    return api.get('/api/admin/auth/me');
  }

  Future<void> logout() {
    return api.postVoid('/api/admin/auth/logout');
  }
}
