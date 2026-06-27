import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/shared/widgets/app_cached_image.dart';

void main() {
  group('AppCachedImage', () {
    testWidgets('shows placeholder icon when imageUrl is null', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AppCachedImage(
            imageUrl: null,
            width: 100,
            height: 100,
          ),
        ),
      ));

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });

    testWidgets('shows placeholder icon when imageUrl is empty', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AppCachedImage(
            imageUrl: '',
            width: 100,
            height: 100,
          ),
        ),
      ));

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });

    testWidgets('uses custom placeholder icon', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AppCachedImage(
            imageUrl: null,
            width: 100,
            height: 100,
            placeholderIcon: Icons.event,
          ),
        ),
      ));

      expect(find.byIcon(Icons.event), findsOneWidget);
    });

    testWidgets('applies borderRadius', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: AppCachedImage(
            imageUrl: null,
            width: 100,
            height: 100,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ));

      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clipRRect.borderRadius, BorderRadius.circular(16));
    });

    testWidgets('handles dark mode placeholder colors', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(
          body: AppCachedImage(imageUrl: null, width: 100, height: 100),
        ),
      ));

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });
  });
}
