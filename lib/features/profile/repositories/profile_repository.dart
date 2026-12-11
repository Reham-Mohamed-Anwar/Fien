import '../../../core/network/api_client.dart';
import '../models/user_profile.dart';

class ProfileRepository {
  final ApiClient api;

  ProfileRepository(this.api);

  Future<UserProfile> getProfile() async {
    final response = await api.get('/api/auth/profile');
    return UserProfile.fromJson(response);
  }

  Future<UserProfile> updateProfile(UserProfile profile) async {
    final response = await api.put(
      '/api/auth/profile',
      body: profile.toUpdateJson(),
    );

    return UserProfile.fromJson(response);
  }
}
