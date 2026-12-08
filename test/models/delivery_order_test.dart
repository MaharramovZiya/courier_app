import 'package:courier_app/features/deliveries/domain/entities/delivery_order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeliveryStatus', () {
    test('advances strictly forward and blocks regressions', () {
      expect(DeliveryStatus.pending.nextStatus, DeliveryStatus.pickedUp);
      expect(DeliveryStatus.pickedUp.nextStatus, DeliveryStatus.onTheWay);
      expect(DeliveryStatus.onTheWay.nextStatus, DeliveryStatus.delivered);
      expect(DeliveryStatus.delivered.nextStatus, isNull);

      expect(
        DeliveryStatus.pending.canTransitionTo(DeliveryStatus.pickedUp),
        isTrue,
      );
      expect(
        DeliveryStatus.pending.canTransitionTo(DeliveryStatus.delivered),
        isFalse,
      );
      expect(
        DeliveryStatus.onTheWay.canTransitionTo(DeliveryStatus.pickedUp),
        isFalse,
      );
      expect(
        DeliveryStatus.delivered.canTransitionTo(DeliveryStatus.pending),
        isFalse,
      );
    });

    test('fromName falls back to pending for unknown values', () {
      expect(DeliveryStatus.fromName('onTheWay'), DeliveryStatus.onTheWay);
      expect(DeliveryStatus.fromName('unknown_value'), DeliveryStatus.pending);
    });
  });

  group('DeliveryOrder', () {
    final created = DateTime.utc(2026, 12, 8, 10, 0);
    final updated = DateTime.utc(2026, 12, 8, 10, 30);

    final sampleOrder = DeliveryOrder(
      id: 'ord-1',
      trackingCode: 'TRK-1234',
      recipientName: 'Aysel Mammadova',
      address: '28 May St 14, Baku',
      status: DeliveryStatus.pickedUp,
      estimatedTime: '30 mins',
      fee: 5.50,
      createdAt: created,
      updatedAt: updated,
      notes: 'Call on arrival',
      statusHistory: [
        DeliveryHistoryEntry(
          status: DeliveryStatus.pending,
          timestamp: created,
          note: 'Order created',
        ),
        DeliveryHistoryEntry(
          status: DeliveryStatus.pickedUp,
          timestamp: updated,
        ),
      ],
    );

    test('serializes to JSON and deserializes back accurately', () {
      final json = sampleOrder.toJson();
      final restored = DeliveryOrder.fromJson(json);

      expect(restored, equals(sampleOrder));
      expect(restored.notes, 'Call on arrival');
      expect(restored.statusHistory.length, 2);
      expect(restored.statusHistory.first.note, 'Order created');
    });

    test('fromJson stays backward-compatible with legacy records', () {
      final legacyJson = <String, dynamic>{
        'id': 'ord-legacy',
        'trackingCode': 'TRK-0001',
        'recipientName': 'Legacy User',
        'address': 'Old Street 1',
        'status': 'onTheWay',
        'estimatedTime': '20 mins',
        'fee': 4.0,
        'createdAt': created.toIso8601String(),
        'updatedAt': updated.toIso8601String(),
      };

      final restored = DeliveryOrder.fromJson(legacyJson);

      expect(restored.notes, isNull);
      expect(restored.statusHistory.length, 1);
      expect(restored.statusHistory.first.status, DeliveryStatus.onTheWay);
      expect(restored.statusHistory.first.timestamp, updated);
    });

    test('copyWith updates specified fields and supports clearing notes', () {
      final nextUpdated = DateTime.utc(2026, 12, 8, 11, 0);
      final modified = sampleOrder.copyWith(
        status: DeliveryStatus.onTheWay,
        updatedAt: nextUpdated,
        clearNotes: true,
      );

      expect(modified.id, sampleOrder.id);
      expect(modified.status, DeliveryStatus.onTheWay);
      expect(modified.updatedAt, nextUpdated);
      expect(modified.notes, isNull);
    });
  });
}
