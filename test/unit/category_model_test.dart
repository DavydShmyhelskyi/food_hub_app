import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/home/domain/category_model.dart';

void main() {
  group('CategoryModel', () {
    const testJson = {
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://example.com/beef.jpg',
      'strCategoryDescription': 'Beef meals',
    };

    test('fromJson parses all fields', () {
      final model = CategoryModel.fromJson(testJson);
      expect(model.id, '1');
      expect(model.name, 'Beef');
      expect(model.thumbnailUrl, 'https://example.com/beef.jpg');
      expect(model.description, 'Beef meals');
    });

    test('fromJson handles null optional fields', () {
      final model = CategoryModel.fromJson({'idCategory': '2', 'strCategory': 'Chicken'});
      expect(model.thumbnailUrl, isNull);
      expect(model.description, isNull);
    });

    test('toJson produces correct map', () {
      final model = CategoryModel.fromJson(testJson);
      final json = model.toJson();
      expect(json['idCategory'], '1');
      expect(json['strCategory'], 'Beef');
    });

    test('toJson and fromJson roundtrip is stable', () {
      final model = CategoryModel.fromJson(testJson);
      final restored = CategoryModel.fromJson(model.toJson());
      expect(restored.id, model.id);
      expect(restored.name, model.name);
      expect(restored.description, model.description);
    });
  });
}
