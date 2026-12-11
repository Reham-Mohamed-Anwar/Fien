
enum PostType {
  lost,
  found,
}

class PostModel {
  final int id;
  final String title;
  final String description;
  final PostType type;
  final String category;
  final String governorate;
  final String city;
  final String area;
  final DateTime date;
  final String? imageUrl;
  final String? localImagePath;
  final bool isCompleted;
  final int likesCount;

  const PostModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.category,
    required this.governorate,
    required this.city,
    required this.area,
    required this.date,
    this.imageUrl,
    this.localImagePath,
    this.isCompleted = false,
    this.likesCount = 0,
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
      governorate: json['governorate'] as String? ?? '',
      city: json['city'] as String? ?? '',
      area: json['street'] as String? ?? '',
      date: DateTime.parse(json['postDate'] as String),
      imageUrl: json['imageReference'] as String?,
      isCompleted: (json['status'] as String?) == 'MATCHED',
    );
  }
}
