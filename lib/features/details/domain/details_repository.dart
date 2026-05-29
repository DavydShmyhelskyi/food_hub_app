import 'meal_details_model.dart';

abstract class DetailsRepository {
  Future<MealDetailsModel?> getMealById(String id);
}
