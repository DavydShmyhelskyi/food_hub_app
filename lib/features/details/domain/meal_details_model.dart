class MealDetailsModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String? instructions;
  final String? thumbnailUrl;
  final String? youtubeUrl;
  final List<String> ingredients;
  final List<String> measures;

  const MealDetailsModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    this.instructions,
    this.thumbnailUrl,
    this.youtubeUrl,
    required this.ingredients,
    required this.measures,
  });

  factory MealDetailsModel.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    final measures = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'] as String?;
      final measure = json['strMeasure$i'] as String?;
      if (ingredient != null && ingredient.trim().isNotEmpty) {
        ingredients.add(ingredient.trim());
        measures.add(measure?.trim() ?? '');
      }
    }
    return MealDetailsModel(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      instructions: json['strInstructions'] as String?,
      thumbnailUrl: json['strMealThumb'] as String?,
      youtubeUrl: json['strYoutube'] as String?,
      ingredients: ingredients,
      measures: measures,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': thumbnailUrl,
      'strYoutube': youtubeUrl,
    };
    for (var i = 0; i < ingredients.length; i++) {
      map['strIngredient${i + 1}'] = ingredients[i];
      map['strMeasure${i + 1}'] = measures[i];
    }
    return map;
  }
}
