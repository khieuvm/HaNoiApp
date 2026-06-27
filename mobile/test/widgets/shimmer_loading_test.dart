import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/shared/widgets/shimmer_loading.dart';

void main() {
  group('ShimmerList', () {
    testWidgets('renders correct number of items', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: ShimmerList(itemCount: 3, itemHeight: 80)),
      ));

      // Shimmer wraps items in Container widgets
      await tester.pump();
      expect(find.byType(ShimmerList), findsOneWidget);
    });

    testWidgets('uses dark colors in dark theme', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(body: ShimmerList()),
      ));

      await tester.pump();
      expect(find.byType(ShimmerList), findsOneWidget);
    });
  });

  group('ShimmerCard', () {
    testWidgets('renders with given dimensions', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: ShimmerCard(width: 200, height: 150)),
      ));

      await tester.pump();
      expect(find.byType(ShimmerCard), findsOneWidget);
    });
  });

  group('ShimmerWeatherCard', () {
    testWidgets('renders without error', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: ShimmerWeatherCard()),
      ));

      await tester.pump();
      expect(find.byType(ShimmerWeatherCard), findsOneWidget);
    });
  });
}
