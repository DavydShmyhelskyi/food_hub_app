import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../domain/category_model.dart';
import '../domain/meal_model.dart';

class MealApiClient {
  final http.Client _client;

  MealApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<List<MealModel>> searchMeals(String query) async {
    final response = await _client.get(
      Uri.parse(ApiConstants.searchMeals(query)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to search meals: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null) return [];
    return (meals as List)
        .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _client.get(
      Uri.parse(ApiConstants.getCategories()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch categories: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final categories = data['categories'] as List;
    return categories
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealModel>> getMealsByCategory(String category) async {
    final response = await _client.get(
      Uri.parse(ApiConstants.filterByCategory(category)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to filter meals: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null) return [];
    return (meals as List)
        .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MealModel?> getRandomMeal() async {
    final response = await _client.get(
      Uri.parse(ApiConstants.getRandomMeal()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to get random meal: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null || (meals as List).isEmpty) return null;
    return MealModel.fromJson(meals.first as Map<String, dynamic>);
  }
}
