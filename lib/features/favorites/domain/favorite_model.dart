class FavoriteModel {
  final String id;
  final String mealId;
  final String name;
  final String? thumbnailUrl;
  final String? category;
  final DateTime addedAt;

  const FavoriteModel({
    required this.id,
    required this.mealId,
    required this.name,
    this.thumbnailUrl,
    this.category,
    required this.addedAt,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json, String docId) =>
      FavoriteModel(
        id: docId,
        mealId: json['mealId'] as String,
        name: json['name'] as String,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        category: json['category'] as String?,
        addedAt: DateTime.fromMillisecondsSinceEpoch(json['addedAt'] as int),
      );

  Map<String, dynamic> toJson() => {
        'mealId': mealId,
        'name': name,
        'thumbnailUrl': thumbnailUrl,
        'category': category,
        'addedAt': addedAt.millisecondsSinceEpoch,
      };
}
