import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/shared/widgets/error_view.dart';

void main() {
  group('ErrorView', () {
    testWidgets('displays message and retry button', (tester) async {
      bool retried = false;

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'Test error message',
            icon: Icons.error,
            onRetry: () => retried = true,
          ),
        ),
      ));

      expect(find.text('Test error message'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      await tester.tap(find.text('Thử lại'));
      expect(retried, isTrue);
    });

    testWidgets('hides retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ErrorView(message: 'No retry'),
        ),
      ));

      expect(find.text('No retry'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('ErrorView.empty shows custom message', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ErrorView.empty(message: 'Không có dữ liệu', icon: Icons.inbox),
        ),
      ));

      expect(find.text('Không có dữ liệu'), findsOneWidget);
      expect(find.byIcon(Icons.inbox), findsOneWidget);
    });

    testWidgets('ErrorView.network shows wifi_off icon', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ErrorView.network(onRetry: () {}),
        ),
      ));

      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });
}
