import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import '../providers/profile_provider.dart';

import 'package:go_router/go_router.dart';
import '../../auth/auth_provider.dart';
import '../../chat/chat_provider.dart';
import '../../../shared/providers/user_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).logout();

      ref.read(currentChatUserIdProvider.notifier).state = null;
      ref.read(userNameProvider.notifier).clearName();

      ref.invalidate(profileProvider);
      ref.invalidate(conversationsProvider);
      ref.invalidate(hiddenConversationsProvider);

      if (!context.mounted) return;

      context.go('/login');
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not provided';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final nameController = TextEditingController(text: profile.userName);
    final phoneController = TextEditingController(text: profile.phoneNum ?? '');
    final dateController = TextEditingController(
      text: profile.dateOfBirth == null
          ? ''
          : '${profile.dateOfBirth!.year.toString().padLeft(4, '0')}-'
                '${profile.dateOfBirth!.month.toString().padLeft(2, '0')}-'
                '${profile.dateOfBirth!.day.toString().padLeft(2, '0')}',
    );
    final governorateController = TextEditingController(
      text: profile.governorate ?? '',
    );

    final formKey = GlobalKey<FormState>();

    try {
      final updatedProfile = await showDialog<UserProfile>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Edit Profile'),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Username is required';
                            }
                            if (value.trim().length > 100) {
                              return 'Maximum 100 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if ((value ?? '').length > 20) {
                              return 'Maximum 20 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: dateController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          onTap: () async {
                            final initialDate =
                                DateTime.tryParse(dateController.text) ??
                                DateTime(2000);

                            final selectedDate = await showDatePicker(
                              context: dialogContext,
                              initialDate: initialDate,
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );

                            if (selectedDate != null) {
                              setDialogState(() {
                                dateController.text =
                                    '${selectedDate.year.toString().padLeft(4, '0')}-'
                                    '${selectedDate.month.toString().padLeft(2, '0')}-'
                                    '${selectedDate.day.toString().padLeft(2, '0')}';
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: governorateController,
                          decoration: const InputDecoration(
                            labelText: 'Governorate',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if ((value ?? '').length > 100) {
                              return 'Maximum 100 characters';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;

                      final dateText = dateController.text.trim();

                      Navigator.pop(
                        dialogContext,
                        UserProfile(
                          userName: nameController.text.trim(),
                          email: profile.email,
                          phoneNum: phoneController.text.trim().isEmpty
                              ? null
                              : phoneController.text.trim(),
                          dateOfBirth: dateText.isEmpty
                              ? null
                              : DateTime.tryParse(dateText),
                          governorate: governorateController.text.trim().isEmpty
                              ? null
                              : governorateController.text.trim(),
                          profileImage: profile.profileImage,
                          createdAt: profile.createdAt,
                        ),
                      );
                    },
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (updatedProfile == null) return;

      await ref.read(profileProvider.notifier).updateProfile(updatedProfile);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update profile: $error')),
        );
      }
    } finally {
      nameController.dispose();
      phoneController.dispose();
      dateController.dispose();
      governorateController.dispose();
    }
  }

  Widget _profileField(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(
          value.isEmpty ? 'Not provided' : value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    final imageUrl = profile.profileImage;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),

        Center(
          child: CircleAvatar(
            radius: 55,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                ? NetworkImage(imageUrl)
                : null,
            child: imageUrl == null || imageUrl.isEmpty
                ? const Icon(Icons.person, size: 55)
                : null,
          ),
        ),

        const SizedBox(height: 16),

        Center(
          child: Text(
            profile.userName,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 6),

        Center(
          child: Text(
            profile.email,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),

        const SizedBox(height: 24),

        FilledButton.icon(
          onPressed: () => _editProfile(context, ref, profile),
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profile'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push('/profile/my-posts'),
          icon: const Icon(Icons.article_outlined),
          label: const Text('My Posts'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: () => _logout(context, ref),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
        const SizedBox(height: 28),

        Text(
          'Personal Information',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 12),

        _profileField(
          context,
          'Username',
          profile.userName,
          Icons.person_outline,
        ),

        _profileField(context, 'Email', profile.email, Icons.email_outlined),

        _profileField(
          context,
          'Phone Number',
          profile.phoneNum ?? '',
          Icons.phone_outlined,
        ),

        _profileField(
          context,
          'Date of Birth',
          _formatDate(profile.dateOfBirth),
          Icons.cake_outlined,
        ),

        _profileField(
          context,
          'Governorate',
          profile.governorate ?? '',
          Icons.location_on_outlined,
        ),

        _profileField(
          context,
          'Member Since',
          _formatDate(profile.createdAt),
          Icons.calendar_month_outlined,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                const Text('Could not load your profile'),
                const SizedBox(height: 12),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(profileProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (profile) => RefreshIndicator(
          onRefresh: () {
            return ref.read(profileProvider.notifier).refreshProfile();
          },
          child: _buildProfile(context, ref, profile),
        ),
      ),
    );
  }
}
