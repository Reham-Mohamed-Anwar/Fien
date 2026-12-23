import '../../../core/network/api_client.dart';

class AuthRepository {
  final ApiClient api;

  AuthRepository(this.api);

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) {
    return api.post('/api/auth/login', body: {
      'login': login.trim(),
      'password': password,
    });
  }

  Future<Map<String, dynamic>> register({
    required String userName,
    required String email,
    required String password,
    required String phoneNum,
    required String dateOfBirth,
    required String governorate,
  }) {
    return api.post('/api/auth/register', body: {
      'userName': userName.trim(),
      'email': email.trim(),
      'password': password,
      'phoneNum': phoneNum.trim(),
      'dateOfBirth': dateOfBirth.trim(),
      'governorate': governorate.trim(),
    });
  }

  Future<Map<String, dynamic>> me() {
    return api.get('/api/auth/profile');
  }

  Future<void> logout() {
    return api.postVoid('/api/auth/logout');
  }
}

