import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/api_client_provider.dart';
import '../../../shared/providers/user_provider.dart';
import '../models/user_profile.dart';
import '../repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
});

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<UserProfile> {
  late ProfileRepository _repository;

  @override
  Future<UserProfile> build() async {
    _repository = ref.watch(profileRepositoryProvider);
    return _repository.getProfile();
  }

  Future<void> updateProfile(UserProfile profile) async {
    final updatedProfile = await _repository.updateProfile(profile);

    state = AsyncData(updatedProfile);

    ref.read(userNameProvider.notifier).updateName(
      updatedProfile.userName,
    );
  }

  Future<void> refreshProfile() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.getProfile);
  }
}
