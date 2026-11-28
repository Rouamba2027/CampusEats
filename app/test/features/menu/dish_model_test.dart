import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/features/menu/data/models/dish_model.dart';

void main() {
  group('DishModel', () {
    test('fromJson parses backend dish with _id and price', () {
      final json = {
        '_id': 'dish_123',
        'name': 'Poulet Yassa',
        'description': 'Poulet mariné au citron',
        'price': 2500,
        'imageUrl': 'https://example.com/yassa.jpg',
        'isAvailable': true,
      };

      final dish = DishModel.fromJson(json);

      expect(dish.id, 'dish_123');
      expect(dish.name, 'Poulet Yassa');
      expect(dish.priceFcfa, 2500);
      expect(dish.isAvailable, true);
    });
  });
}
