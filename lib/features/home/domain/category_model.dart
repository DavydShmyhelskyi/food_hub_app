class CategoryModel {
  final String id;
  final String name;
  final String? thumbnailUrl;
  final String? description;

  const CategoryModel({
    required this.id,
    required this.name,
    this.thumbnailUrl,
    this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['idCategory'] as String? ?? '',
        name: json['strCategory'] as String? ?? '',
        thumbnailUrl: json['strCategoryThumb'] as String?,
        description: json['strCategoryDescription'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'idCategory': id,
        'strCategory': name,
        'strCategoryThumb': thumbnailUrl,
        'strCategoryDescription': description,
      };
}
