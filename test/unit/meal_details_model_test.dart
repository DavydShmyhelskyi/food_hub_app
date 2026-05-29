import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/details/domain/meal_details_model.dart';

void main() {
  group('MealDetailsModel', () {
    final testJson = {
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'Mix and cook for 30 minutes.',
      'strMealThumb': 'https://example.com/image.jpg',
      'strYoutube': 'https://youtube.com/watch?v=test',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': 'water',
      'strMeasure2': '1/2 cup',
      'strIngredient3': '',
    };

    test('fromJson parses ingredients and measures', () {
      final model = MealDetailsModel.fromJson(testJson);
      expect(model.ingredients.length, 2);
      expect(model.ingredients[0], 'soy sauce');
      expect(model.measures[0], '3/4 cup');
      expect(model.ingredients[1], 'water');
    });

    test('fromJson parses base fields', () {
      final model = MealDetailsModel.fromJson(testJson);
      expect(model.id, '52772');
      expect(model.name, 'Teriyaki Chicken Casserole');
      expect(model.instructions, 'Mix and cook for 30 minutes.');
    });

    test('empty ingredients are excluded', () {
      final model = MealDetailsModel.fromJson(testJson);
      expect(model.ingredients.contains(''), isFalse);
    });

    test('toJson round trip preserves ingredient count', () {
      final model = MealDetailsModel.fromJson(testJson);
      final json = model.toJson();
      final restored = MealDetailsModel.fromJson(json);
      expect(restored.ingredients.length, model.ingredients.length);
    });

    test('toJson includes all required keys', () {
      final model = MealDetailsModel.fromJson(testJson);
      final json = model.toJson();
      expect(json.containsKey('idMeal'), isTrue);
      expect(json.containsKey('strMeal'), isTrue);
      expect(json.containsKey('strInstructions'), isTrue);
    });
  });
}
