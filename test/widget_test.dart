import 'package:courier_app/app/courier_app.dart';
import 'package:courier_app/features/deliveries/data/repositories/courier_delivery_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Loads mock deliveries, filters, and advances status', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Courier Tracker'), findsOneWidget);
    expect(find.text('TRK-2605'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Delivered'));
    await tester.pumpAndSettle();
    expect(find.text('TRK-2604'), findsOneWidget);
    expect(find.text('TRK-2601'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TRK-2602'));
    await tester.pumpAndSettle();

    final actionButton = find.text('Mark as Picked Up');
    await tester.scrollUntilVisible(actionButton, 200);
    expect(actionButton, findsOneWidget);

    await tester.tap(actionButton);
    await tester.pumpAndSettle();
    expect(find.text('Start Delivery (On the Way)'), findsOneWidget);
  });

  testWidgets('Creates a delivery with notes, edits notes, and deletes it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Delivery'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Recipient Name'),
      'Orkhan Veliyev',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Delivery Address'),
      'Istiglaliyyat St 12, Baku',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Delivery Fee (\$)'),
      '9.50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Delivery Notes (Optional)'),
      'Call at lobby',
    );

    await tester.tap(find.text('Create Delivery'));
    await tester.pumpAndSettle();

    expect(find.text('Orkhan Veliyev'), findsOneWidget);

    await tester.tap(find.text('Orkhan Veliyev'));
    await tester.pumpAndSettle();

    expect(find.text('Call at lobby'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Gate code 9090');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Gate code 9090'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete delivery'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Orkhan Veliyev'), findsNothing);
  });

  testWidgets('Toggles theme mode and changes sort order', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('System Theme (tap to switch)'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Light Theme (tap to switch)'), findsOneWidget);

    await tester.tap(find.byTooltip('Sort deliveries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highest Fee'));
    await tester.pumpAndSettle();

    expect(find.text('Highest Fee'), findsOneWidget);
  });

  testWidgets('Search shows empty state and clears filters cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'NON-EXISTENT-999');
    await tester.pumpAndSettle();

    expect(find.text('No matching deliveries'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('TRK-2605'), findsOneWidget);
  });

  testWidgets(
    'Simulated network error displays ErrorView and recovers on retry',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        CourierApp(
          deliveryRepository: CourierDeliveryRepository(
            networkDelay: Duration.zero,
          ),
        ),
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

      expect(find.text('TRK-2605'), findsOneWidget);
    },
  );

  testWidgets('New Delivery form validates empty fields and non-finite fee', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Delivery'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Delivery Fee (\$)'),
      'Infinity',
    );
    await tester.tap(find.text('Create Delivery'));
    await tester.pumpAndSettle();

    expect(find.text('Recipient name is required.'), findsOneWidget);
    expect(find.text('Delivery address is required.'), findsOneWidget);
    expect(find.text('Enter a valid amount greater than 0.'), findsOneWidget);
  });

  testWidgets('Reset Demo Data restores deleted orders after confirmation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('TRK-2605'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete delivery'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('TRK-2605'), findsNothing);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Demo Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();

    expect(find.text('TRK-2605'), findsOneWidget);
  });

  testWidgets(
    'Renders without overflow on narrow 320px screen with 1.3x text',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: CourierApp(
            deliveryRepository: CourierDeliveryRepository(
              networkDelay: Duration.zero,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Open New Delivery sheet on narrow viewport.
      await tester.tap(find.text('New Delivery'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // Open Operational Summary sheet on narrow viewport.
      await tester.tap(find.byTooltip('Operational Summary'));
      await tester.pumpAndSettle();
      expect(find.text('Operational Summary'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close summary'));
      await tester.pumpAndSettle();

      // Open a delivered order detail screen (includes completed banner).
      await tester.tap(find.widgetWithText(ChoiceChip, 'Delivered'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('TRK-2604'));
      await tester.tap(find.text('TRK-2604'));
      await tester.pumpAndSettle();

      final completedBanner = find.text('This delivery has been completed.');
      await tester.scrollUntilVisible(completedBanner, 200);
      expect(completedBanner, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Opens operational summary, copies report, and duplicates order',
    (WidgetTester tester) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        CourierApp(
          deliveryRepository: CourierDeliveryRepository(
            networkDelay: Duration.zero,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Operational Summary'));
      await tester.pumpAndSettle();
      expect(find.text('Total Fees'), findsOneWidget);
      expect(find.text('Average Fee'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy Report'));
      await tester.pumpAndSettle();

      expect(copiedText, contains('Courier Operations Summary'));
      expect(find.text('Summary report copied to clipboard.'), findsOneWidget);

      // Quick-advance first pending order directly from its card.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next: Picked Up').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('moved to Picked Up.'), findsOneWidget);

      // Duplicate order from detail screen.
      await tester.ensureVisible(find.text('TRK-2605'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TRK-2605'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Duplicate delivery'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Duplicated as TRK-'), findsOneWidget);
    },
  );

  testWidgets('Switches locale between EN and AZ cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CourierApp(
        deliveryRepository: CourierDeliveryRepository(
          networkDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Courier Tracker'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Kuryer İzləmə'), findsOneWidget);
    expect(find.text('AZ'), findsOneWidget);
    expect(find.text('Yeni Çatdırılma'), findsOneWidget);

    await tester.tap(find.text('AZ'));
    await tester.pumpAndSettle();

    expect(find.text('Courier Tracker'), findsOneWidget);
  });

  testWidgets(
    'End-to-end flow: create order -> advance to Delivered -> verify counters',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        CourierApp(
          deliveryRepository: CourierDeliveryRepository(
            networkDelay: Duration.zero,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially 6 total, 2 delivered.
      expect(find.text('6'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.text('New Delivery'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Recipient Name'),
        'Samir Huseynov',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Delivery Address'),
        'Neftchilar Ave 77, Baku',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Delivery Fee (\$)'),
        '12.00',
      );
      await tester.tap(find.text('Create Delivery'));
      await tester.pumpAndSettle();

      // Now 7 total.
      expect(find.text('7'), findsOneWidget);

      await tester.tap(find.text('Samir Huseynov'));
      await tester.pumpAndSettle();

      // Advance Pending -> Picked Up -> On the Way -> Delivered.
      for (final label in [
        'Mark as Picked Up',
        'Start Delivery (On the Way)',
        'Mark as Delivered',
      ]) {
        await tester.drag(find.byType(ListView), const Offset(0, -800));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      expect(find.text('This delivery has been completed.'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Now 7 total, 3 delivered.
      expect(find.text('7'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    },
  );

  testWidgets(
    'JSON restore dialog rejects invalid JSON and restores valid JSON',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        CourierApp(
          deliveryRepository: CourierDeliveryRepository(
            networkDelay: Duration.zero,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Operational Summary'));
      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Restore JSON'));
      await tester.pumpAndSettle();

      // Test malformed JSON shows inline error.
      await tester.enterText(find.byType(TextField).last, '{invalid-json');
      await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Malformed JSON'), findsOneWidget);

      // Paste valid single-order JSON backup.
      const validBackup = '''
    [
      {
        "id": "ord-restored-1",
        "trackingCode": "TRK-7777",
        "recipientName": "Restored Customer",
        "address": "Baku Boulevard 1",
        "status": "pending",
        "estimatedTime": "25 mins",
        "fee": 8.5
      }
    ]
    ''';
      await tester.enterText(find.byType(TextField).last, validBackup);
      await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
      await tester.pumpAndSettle();

      expect(
        find.text('Restored 1 deliveries from JSON backup.'),
        findsOneWidget,
      );
      expect(find.text('TRK-7777'), findsOneWidget);
      expect(find.text('Restored Customer'), findsOneWidget);
    },
  );
}
