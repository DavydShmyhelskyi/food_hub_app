class MealModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String? thumbnailUrl;

  const MealModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    this.thumbnailUrl,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) => MealModel(
        id: json['idMeal'] as String? ?? '',
        name: json['strMeal'] as String? ?? '',
        category: json['strCategory'] as String? ?? '',
        area: json['strArea'] as String? ?? '',
        thumbnailUrl: json['strMealThumb'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strCategory': category,
        'strArea': area,
        'strMealThumb': thumbnailUrl,
      };
}
