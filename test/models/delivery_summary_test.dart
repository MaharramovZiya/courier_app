import 'dart:convert';

import 'package:courier_app/features/deliveries/domain/entities/delivery_order.dart';
import 'package:courier_app/features/deliveries/domain/entities/delivery_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeliverySummary', () {
    test('handles empty order list without division by zero', () {
      final summary = DeliverySummary.fromOrders(const []);

      expect(summary.totalOrders, 0);
      expect(summary.activeOrders, 0);
      expect(summary.deliveredOrders, 0);
      expect(summary.totalFees, 0.0);
      expect(summary.averageFee, 0.0);
      expect(summary.statusBreakdown[DeliveryStatus.pending], 0);
      expect(summary.toFormattedText(), contains('Total Orders: 0'));
    });

    test('computes metrics and formats Text, CSV, and JSON exports', () {
      final now = DateTime.utc(2026, 12, 8, 12, 0);
      final orders = [
        DeliveryOrder(
          id: '1',
          trackingCode: 'TRK-1001',
          recipientName: 'Aysel, M.',
          address: '28 May St "Block A", Baku',
          status: DeliveryStatus.pending,
          estimatedTime: '30 mins',
          fee: 6.00,
          createdAt: now,
          updatedAt: now,
          notes: 'Call on arrival',
        ),
        DeliveryOrder(
          id: '2',
          trackingCode: 'TRK-1002',
          recipientName: 'Elvin Aliyev',
          address: 'Nizami St 92, Baku',
          status: DeliveryStatus.delivered,
          estimatedTime: 'Delivered',
          fee: 4.00,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final summary = DeliverySummary.fromOrders(orders);

      expect(summary.totalOrders, 2);
      expect(summary.activeOrders, 1);
      expect(summary.deliveredOrders, 1);
      expect(summary.totalFees, 10.00);
      expect(summary.averageFee, 5.00);
      expect(summary.statusBreakdown[DeliveryStatus.pending], 1);
      expect(summary.statusBreakdown[DeliveryStatus.delivered], 1);

      final text = summary.toFormattedText();
      expect(text, contains('Total Delivery Fees: \$10.00'));
      expect(text, contains('Average Fee: \$5.00'));
      expect(text, contains('- Pending: 1'));

      final csv = summary.toCsv();
      expect(csv, contains('"Aysel, M."'));
      expect(csv, contains('"28 May St ""Block A"", Baku"'));

      final decodedJson =
          jsonDecode(summary.toJsonString()) as Map<String, dynamic>;
      expect(decodedJson['summary']['totalOrders'], 2);
      expect(decodedJson['summary']['averageFee'], 5.0);
      expect((decodedJson['orders'] as List).length, 2);
    });
  });
}
