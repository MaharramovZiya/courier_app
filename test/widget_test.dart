import 'package:courier_app/main.dart';
import 'package:courier_app/services/courier_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Loads mock deliveries, filters, and advances status', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(service: CourierService(networkDelay: Duration.zero)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Courier Tracker'), findsOneWidget);
    expect(find.text('CR-2026-001'), findsOneWidget);
    expect(find.text('Aysel Mammadova'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Delivered'));
    await tester.pumpAndSettle();
    expect(find.text('CR-2026-004'), findsOneWidget);
    expect(find.text('CR-2026-001'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CR-2026-002'));
    await tester.tap(find.text('CR-2026-002'));
    await tester.pumpAndSettle();

    final actionButton = find.text('Mark as Picked Up');
    await tester.scrollUntilVisible(actionButton, 200);
    expect(actionButton, findsOneWidget);

    await tester.tap(actionButton);
    await tester.pumpAndSettle();
    expect(find.text('Start Delivery (On the Way)'), findsOneWidget);
  });

  testWidgets('Search shows empty state and clears filters cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(service: CourierService(networkDelay: Duration.zero)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'NON-EXISTENT-999');
    await tester.pumpAndSettle();

    expect(find.text('No matching deliveries'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('CR-2026-001'), findsOneWidget);
  });

  testWidgets(
    'Simulated network error displays ErrorView and recovers on retry',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        CourierApp(service: CourierService(networkDelay: Duration.zero)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simulate Network Error'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('CR-2026-001'), findsOneWidget);
    },
  );
}
