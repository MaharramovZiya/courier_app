import 'package:courier_app/main.dart';
import 'package:courier_app/providers/delivery_provider.dart';
import 'package:courier_app/services/courier_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Loads mock deliveries, filters, and advances status', (
    WidgetTester tester,
  ) async {
    final provider = DeliveryProvider(
      service: CourierService(networkDelay: Duration.zero),
    )..loadOrders();

    await tester.pumpWidget(CourierApp(provider: provider));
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
}
