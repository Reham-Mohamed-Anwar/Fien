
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
}
