class CategoryModel {
  final int categoryId;
  final String categoryName;
  final bool sensitive;

  const CategoryModel({
    required this.categoryId,
    required this.categoryName,
    required this.sensitive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: (json['categoryId'] as num).toInt(),
      categoryName: json['categoryName'] as String,
      sensitive: json['sensitive'] as bool,
    );
  }
}
