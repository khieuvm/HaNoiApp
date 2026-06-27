import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/features/directory/data/directory_item_model.dart';

void main() {
  group('DirectoryItemModel', () {
    test('fromJson parses all fields', () {
      final json = {
        'id': '1',
        'name': 'Cafe ABC',
        'nameVi': 'Quán cà phê ABC',
        'description': 'A nice cafe',
        'address': '123 Phố Huế',
        'lat': 21.024,
        'lng': 105.857,
        'phone': '0123456789',
        'website': 'https://cafe.abc',
        'imageUrl': 'https://example.com/img.jpg',
        'hours': {'mon': '08:00-22:00', 'tue': '08:00-22:00'},
        'rating': 4.5,
        'priceLevel': 2,
        'categoryId': 'cat1',
        'category': {'id': 'cat1', 'name': 'Food', 'nameVi': 'Ẩm thực'},
      };

      final model = DirectoryItemModel.fromJson(json);

      expect(model.id, '1');
      expect(model.name, 'Cafe ABC');
      expect(model.nameVi, 'Quán cà phê ABC');
      expect(model.lat, 21.024);
      expect(model.phone, '0123456789');
      expect(model.rating, 4.5);
      expect(model.priceLevel, 2);
      expect(model.hours, isNotNull);
    });

    test('displayName prefers nameVi', () {
      final model = DirectoryItemModel(id: '1', name: 'English', nameVi: 'Vietnamese');
      expect(model.displayName, 'Vietnamese');
    });

    test('displayName falls back to name', () {
      final model = DirectoryItemModel(id: '1', name: 'English');
      expect(model.displayName, 'English');
    });

    test('priceLevelText returns dong symbols', () {
      final model = DirectoryItemModel(id: '1', name: 'Test', priceLevel: 3);
      expect(model.priceLevelText, '₫₫₫');
    });

    test('priceLevelText returns empty for null', () {
      final model = DirectoryItemModel(id: '1', name: 'Test');
      expect(model.priceLevelText, '');
    });

    test('hasLocation true when lat and lng present', () {
      final model = DirectoryItemModel(id: '1', name: 'Test', lat: 21.0, lng: 105.8);
      expect(model.hasLocation, isTrue);
    });

    test('hasLocation false when lat or lng missing', () {
      final model = DirectoryItemModel(id: '1', name: 'Test', lat: 21.0);
      expect(model.hasLocation, isFalse);
    });

    test('fromJson handles minimal data', () {
      final json = <String, dynamic>{};
      final model = DirectoryItemModel.fromJson(json);

      expect(model.id, '');
      expect(model.name, '');
      expect(model.nameVi, isNull);
      expect(model.hours, isNull);
      expect(model.rating, isNull);
    });
  });
}
