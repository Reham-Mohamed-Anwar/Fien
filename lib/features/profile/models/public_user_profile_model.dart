
class PublicUserProfile {
  final int userId;
  final String userName;
  final String? profileImage;
  final String? governorate;
  final DateTime? createdAt;

  const PublicUserProfile({
    required this.userId,
    required this.userName,
    this.profileImage,
    this.governorate,
    this.createdAt,
  });

  factory PublicUserProfile.fromJson(Map<String, dynamic> json) {
    return PublicUserProfile(
      userId: (json['userId'] as num).toInt(),
      userName: json['userName'] as String? ?? 'Unknown User',
      profileImage: json['profileImage'] as String?,
      governorate: json['governorate'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
    );
  }
}
