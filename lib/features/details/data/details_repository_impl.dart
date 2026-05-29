import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../domain/details_repository.dart';
import '../domain/meal_details_model.dart';

class DetailsRepositoryImpl implements DetailsRepository {
  final http.Client _client;

  DetailsRepositoryImpl({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<MealDetailsModel?> getMealById(String id) async {
    final response = await _client.get(
      Uri.parse(ApiConstants.getMealById(id)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch meal details: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null || (meals as List).isEmpty) return null;
    return MealDetailsModel.fromJson(meals.first as Map<String, dynamic>);
  }
}
