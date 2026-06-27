import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/features/events/data/event_model.dart';

void main() {
  group('EventModel', () {
    test('fromJson parses all fields', () {
      final json = {
        'id': '1',
        'title': 'Test Event',
        'titleVi': 'Sự kiện test',
        'description': 'A test event',
        'imageUrl': 'https://example.com/img.jpg',
        'startDate': '2025-01-15T10:00:00.000Z',
        'endDate': '2025-01-15T18:00:00.000Z',
        'location': 'Opera House',
        'address': '1 Tràng Tiền, Hoàn Kiếm',
        'lat': 21.024,
        'lng': 105.857,
        'price': '100.000đ',
        'source': 'scraper',
        'sourceUrl': 'https://example.com',
        'status': 'PUBLISHED',
        'categoryId': 'cat1',
        'category': {'id': 'cat1', 'name': 'Music', 'nameVi': 'Âm nhạc'},
      };

      final model = EventModel.fromJson(json);

      expect(model.id, '1');
      expect(model.title, 'Test Event');
      expect(model.titleVi, 'Sự kiện test');
      expect(model.startDate, DateTime.parse('2025-01-15T10:00:00.000Z'));
      expect(model.endDate, DateTime.parse('2025-01-15T18:00:00.000Z'));
      expect(model.lat, 21.024);
      expect(model.price, '100.000đ');
      expect(model.source, 'scraper');
    });

    test('displayTitle prefers titleVi', () {
      final model = EventModel(
        id: '1',
        title: 'English',
        titleVi: 'Vietnamese',
        startDate: DateTime.now(),
      );
      expect(model.displayTitle, 'Vietnamese');
    });

    test('displayTitle falls back to title', () {
      final model = EventModel(
        id: '1',
        title: 'English',
        startDate: DateTime.now(),
      );
      expect(model.displayTitle, 'English');
    });

    test('categoryName returns Vietnamese name', () {
      final model = EventModel(
        id: '1',
        title: 'Test',
        startDate: DateTime.now(),
        category: {'name': 'Music', 'nameVi': 'Âm nhạc'},
      );
      expect(model.categoryName, 'Âm nhạc');
    });

    test('categoryName defaults to Chung', () {
      final model = EventModel(
        id: '1',
        title: 'Test',
        startDate: DateTime.now(),
      );
      expect(model.categoryName, 'Chung');
    });

    test('fromJson handles nulls and defaults', () {
      final json = {
        'id': '1',
        'title': 'Minimal',
        'startDate': '2025-06-01T00:00:00.000Z',
      };
      final model = EventModel.fromJson(json);

      expect(model.titleVi, isNull);
      expect(model.endDate, isNull);
      expect(model.price, 'Free');
      expect(model.status, 'PUBLISHED');
      expect(model.imageUrl, isNull);
    });
  });
}
