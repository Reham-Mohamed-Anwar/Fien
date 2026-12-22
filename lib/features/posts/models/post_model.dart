enum PostType { lost, found }

class PostModel {
  final int id;
  final String title;
  final String description;
  final PostType type;
  final String category;
  final int? categoryId;
  final int? locationId;
  final String governorate;
  final String city;
  final String area;
  final DateTime date;
  final String? imageUrl;
  final String? localImagePath;
  final bool isCompleted;
  final int likesCount;

  // Post owner information
  final int? ownerId;
  final String? ownerName;
  final String? ownerProfileImage;

  const PostModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.category,
    this.categoryId,
    this.locationId,
    required this.governorate,
    required this.city,
    required this.area,
    required this.date,
    this.imageUrl,
    this.localImagePath,
    this.isCompleted = false,
    this.likesCount = 0,
    this.ownerId,
    this.ownerName,
    this.ownerProfileImage,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: (json['postId'] as num).toInt(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      type: (json['type'] as String).toUpperCase() == 'FOUND'
          ? PostType.found
          : PostType.lost,
      category: json['categoryName'] as String? ?? '',
      categoryId: (json['categoryId'] as num?)?.toInt(),
      locationId: (json['locationId'] as num?)?.toInt(),
      governorate: json['governorate'] as String? ?? '',
      city: json['city'] as String? ?? '',
      area: json['street'] as String? ?? '',
      date: DateTime.parse(json['postDate'] as String),
      imageUrl: json['imageReference'] as String?,
      isCompleted: (json['status'] as String?) == 'MATCHED',
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,

      // Parse post owner information
      ownerId: (json['ownerId'] as num?)?.toInt(),
      ownerName: json['ownerName'] as String?,
      ownerProfileImage: json['ownerProfileImage'] as String?,
    );
  }
}
