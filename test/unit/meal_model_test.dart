import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/home/domain/meal_model.dart';

void main() {
  group('MealModel', () {
    const testJson = {
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strMealThumb': 'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
    };

    test('fromJson parses all fields correctly', () {
      final model = MealModel.fromJson(testJson);
      expect(model.id, '52772');
      expect(model.name, 'Teriyaki Chicken Casserole');
      expect(model.category, 'Chicken');
      expect(model.area, 'Japanese');
      expect(model.thumbnailUrl, isNotNull);
    });

    test('fromJson handles missing optional fields', () {
      final model = MealModel.fromJson({'idMeal': '1', 'strMeal': 'Test', 'strCategory': '', 'strArea': ''});
      expect(model.thumbnailUrl, isNull);
      expect(model.area, '');
    });

    test('toJson produces correct map', () {
      final model = MealModel.fromJson(testJson);
      final json = model.toJson();
      expect(json['idMeal'], '52772');
      expect(json['strMeal'], 'Teriyaki Chicken Casserole');
      expect(json['strCategory'], 'Chicken');
    });

    test('toJson and fromJson are inverse operations', () {
      final original = MealModel.fromJson(testJson);
      final roundTripped = MealModel.fromJson(original.toJson());
      expect(roundTripped.id, original.id);
      expect(roundTripped.name, original.name);
      expect(roundTripped.category, original.category);
    });
  });
}
