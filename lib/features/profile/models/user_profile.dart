class UserProfile {
  final int? userId;
  final String userName;
  final String email;
  final String? phoneNum;
  final DateTime? dateOfBirth;
  final String? governorate;
  final String? profileImage;
  final DateTime? createdAt;

  const UserProfile({
    this.userId,
    required this.userName,
    required this.email,
    this.phoneNum,
    this.dateOfBirth,
    this.governorate,
    this.profileImage,
    this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: (json['userId'] as num?)?.toInt(),
      userName: json['userName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNum: json['phoneNum'] as String?,
      dateOfBirth: json['dateOfBirth'] == null
          ? null
          : DateTime.tryParse(json['dateOfBirth'].toString()),
      governorate: json['governorate'] as String?,
      profileImage: json['profileImage'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'userName': userName,
      'phoneNum': phoneNum,
      'dateOfBirth': dateOfBirth == null
          ? null
          : '${dateOfBirth!.year.toString().padLeft(4, '0')}-'
            '${dateOfBirth!.month.toString().padLeft(2, '0')}-'
            '${dateOfBirth!.day.toString().padLeft(2, '0')}',
      'governorate': governorate,
      'profileImage': profileImage,
    };
  }
}
