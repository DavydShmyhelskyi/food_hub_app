import 'meal_model.dart';
import 'category_model.dart';

abstract class HomeRepository {
  Future<List<MealModel>> searchMeals(String query);
  Future<List<CategoryModel>> getCategories();
  Future<List<MealModel>> getMealsByCategory(String category);
  Future<MealModel?> getRandomMeal();
}
