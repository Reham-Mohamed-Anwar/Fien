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
  final String status;

  /// IDs, official documents and similar items: no images.
  final bool sensitive;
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
    this.status = 'PUBLISHED',
    this.sensitive = false,
    this.likesCount = 0,
    this.ownerId,
    this.ownerName,
    this.ownerProfileImage,
  });

  /// The item was returned; both sides confirmed the handover.
  bool get isCompleted => status == 'COMPLETED';

  /// Both sides confirmed the match, but the item is not returned yet.
  bool get isPending => status == 'PENDING';
  bool get isMatched => status == 'MATCHED';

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
      status: json['status'] as String? ?? 'PUBLISHED',
      sensitive: json['sensitive'] as bool? ?? false,
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,

      // Parse post owner information
      ownerId: (json['ownerId'] as num?)?.toInt(),
      ownerName: json['ownerName'] as String?,
      ownerProfileImage: json['ownerProfileImage'] as String?,
    );
  }
}
