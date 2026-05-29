import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/favorites/domain/favorite_model.dart';

void main() {
  group('FavoriteModel', () {
    final testDate = DateTime(2026, 5, 26, 12, 0);
    final testJson = {
      'mealId': '52772',
      'name': 'Teriyaki Chicken',
      'thumbnailUrl': 'https://example.com/img.jpg',
      'category': 'Chicken',
      'addedAt': testDate.millisecondsSinceEpoch,
    };

    test('fromJson parses all fields', () {
      final model = FavoriteModel.fromJson(testJson, 'doc123');
      expect(model.id, 'doc123');
      expect(model.mealId, '52772');
      expect(model.name, 'Teriyaki Chicken');
      expect(model.thumbnailUrl, 'https://example.com/img.jpg');
      expect(model.category, 'Chicken');
      expect(model.addedAt.millisecondsSinceEpoch, testDate.millisecondsSinceEpoch);
    });

    test('fromJson handles null optional fields', () {
      final json = {
        'mealId': '1',
        'name': 'Test',
        'addedAt': testDate.millisecondsSinceEpoch,
      };
      final model = FavoriteModel.fromJson(json, 'id');
      expect(model.thumbnailUrl, isNull);
      expect(model.category, isNull);
    });

    test('toJson produces correct map', () {
      final model = FavoriteModel.fromJson(testJson, 'doc123');
      final json = model.toJson();
      expect(json['mealId'], '52772');
      expect(json['name'], 'Teriyaki Chicken');
      expect(json['addedAt'], testDate.millisecondsSinceEpoch);
    });

    test('toJson does not include doc id', () {
      final model = FavoriteModel.fromJson(testJson, 'doc123');
      final json = model.toJson();
      expect(json.containsKey('id'), isFalse);
    });

    test('roundtrip preserves all values', () {
      final original = FavoriteModel.fromJson(testJson, 'doc123');
      final restored = FavoriteModel.fromJson(original.toJson(), original.id);
      expect(restored.mealId, original.mealId);
      expect(restored.name, original.name);
      expect(restored.addedAt.millisecondsSinceEpoch,
          original.addedAt.millisecondsSinceEpoch);
    });
  });
}
