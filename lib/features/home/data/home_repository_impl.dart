import '../domain/category_model.dart';
import '../domain/home_repository.dart';
import '../domain/meal_model.dart';
import 'meal_api_client.dart';

class HomeRepositoryImpl implements HomeRepository {
  final MealApiClient _client;

  HomeRepositoryImpl(this._client);

  @override
  Future<List<MealModel>> searchMeals(String query) => _client.searchMeals(query);

  @override
  Future<List<CategoryModel>> getCategories() => _client.getCategories();

  @override
  Future<List<MealModel>> getMealsByCategory(String category) =>
      _client.getMealsByCategory(category);

  @override
  Future<MealModel?> getRandomMeal() => _client.getRandomMeal();
}
