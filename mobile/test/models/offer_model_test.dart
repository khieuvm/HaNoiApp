import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/features/offers/data/offer_model.dart';

void main() {
  group('OfferModel', () {
    test('fromJson parses all fields', () {
      final json = {
        'id': '1',
        'title': 'Test Offer',
        'titleVi': 'Ưu đãi test',
        'description': 'A test offer',
        'imageUrl': 'https://example.com/img.jpg',
        'discount': '20%',
        'merchant': 'ABC Shop',
        'validFrom': '2025-01-01T00:00:00.000Z',
        'validTo': '2025-12-31T23:59:59.000Z',
        'promoCode': 'SAVE20',
        'sourceUrl': 'https://example.com/offer',
        'status': 'PUBLISHED',
        'categoryId': 'cat1',
        'category': {'id': 'cat1', 'name': 'Food', 'nameVi': 'Ẩm thực'},
      };

      final model = OfferModel.fromJson(json);

      expect(model.id, '1');
      expect(model.title, 'Test Offer');
      expect(model.titleVi, 'Ưu đãi test');
      expect(model.discount, '20%');
      expect(model.merchant, 'ABC Shop');
      expect(model.promoCode, 'SAVE20');
      expect(model.validFrom, DateTime.parse('2025-01-01T00:00:00.000Z'));
    });

    test('displayTitle prefers titleVi', () {
      final model = OfferModel(id: '1', title: 'English', titleVi: 'Vietnamese');
      expect(model.displayTitle, 'Vietnamese');
    });

    test('displayTitle falls back to title', () {
      final model = OfferModel(id: '1', title: 'English');
      expect(model.displayTitle, 'English');
    });

    test('isExpired returns true for past date', () {
      final model = OfferModel(
        id: '1',
        title: 'Old Offer',
        validTo: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(model.isExpired, isTrue);
    });

    test('isExpired returns false for future date', () {
      final model = OfferModel(
        id: '1',
        title: 'Active Offer',
        validTo: DateTime.now().add(const Duration(days: 30)),
      );
      expect(model.isExpired, isFalse);
    });

    test('daysLeft calculates correctly', () {
      final model = OfferModel(
        id: '1',
        title: 'Test',
        validTo: DateTime.now().add(const Duration(days: 5)),
      );
      expect(model.daysLeft, greaterThanOrEqualTo(4));
      expect(model.daysLeft, lessThanOrEqualTo(5));
    });

    test('daysLeft returns null for expired offer', () {
      final model = OfferModel(
        id: '1',
        title: 'Test',
        validTo: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(model.daysLeft, isNull);
    });

    test('daysLeft returns null when validTo is null', () {
      final model = OfferModel(id: '1', title: 'Test');
      expect(model.daysLeft, isNull);
    });

    test('fromJson handles nulls and defaults', () {
      final json = {'id': '1', 'title': 'Minimal'};
      final model = OfferModel.fromJson(json);

      expect(model.titleVi, isNull);
      expect(model.discount, isNull);
      expect(model.promoCode, isNull);
      expect(model.status, 'PUBLISHED');
    });
  });
}
