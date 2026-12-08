import 'dart:convert';

import '../../../../core/utils/formatters.dart';
import 'delivery_order.dart';

/// Immutable operational summary and Text/CSV/JSON export formatter.
class DeliverySummary {
  const DeliverySummary({
    required this.totalOrders,
    required this.activeOrders,
    required this.deliveredOrders,
    required this.totalFees,
    required this.averageFee,
    required this.statusBreakdown,
    required this.orders,
  });

  final int totalOrders;
  final int activeOrders;
  final int deliveredOrders;
  final double totalFees;
  final double averageFee;
  final Map<DeliveryStatus, int> statusBreakdown;
  final List<DeliveryOrder> orders;

  factory DeliverySummary.fromOrders(List<DeliveryOrder> orders) {
    final breakdown = <DeliveryStatus, int>{
      for (final status in DeliveryStatus.values) status: 0,
    };

    var activeCount = 0;
    var deliveredCount = 0;
    var totalFees = 0.0;

    for (final order in orders) {
      breakdown[order.status] = (breakdown[order.status] ?? 0) + 1;
      if (order.status.isActive) {
        activeCount++;
      } else {
        deliveredCount++;
      }
      totalFees += order.fee;
    }

    final totalOrders = orders.length;
    final averageFee = totalOrders == 0 ? 0.0 : totalFees / totalOrders;

    return DeliverySummary(
      totalOrders: totalOrders,
      activeOrders: activeCount,
      deliveredOrders: deliveredCount,
      totalFees: totalFees,
      averageFee: averageFee,
      statusBreakdown: Map<DeliveryStatus, int>.unmodifiable(breakdown),
      orders: List<DeliveryOrder>.unmodifiable(orders),
    );
  }

  String toFormattedText() {
    final buffer = StringBuffer()
      ..writeln('Courier Operations Summary')
      ..writeln('==========================')
      ..writeln('Total Orders: $totalOrders')
      ..writeln('Active Orders: $activeOrders')
      ..writeln('Delivered Orders: $deliveredOrders')
      ..writeln('Total Delivery Fees: ${Formatters.currency(totalFees)}')
      ..writeln('Average Fee: ${Formatters.currency(averageFee)}')
      ..writeln('')
      ..writeln('Status Breakdown:');

    for (final status in DeliveryStatus.values) {
      buffer.writeln('- ${status.label}: ${statusBreakdown[status] ?? 0}');
    }

    return buffer.toString().trimRight();
  }

  String toCsv() {
    final buffer = StringBuffer()
      ..writeln(
        'tracking_code,recipient_name,address,status,estimated_time,fee,notes',
      );

    for (final order in orders) {
      buffer.writeln(
        [
          Formatters.escapeCsvField(order.trackingCode),
          Formatters.escapeCsvField(order.recipientName),
          Formatters.escapeCsvField(order.address),
          Formatters.escapeCsvField(order.status.label),
          Formatters.escapeCsvField(order.estimatedTime),
          order.fee.toStringAsFixed(2),
          Formatters.escapeCsvField(order.notes ?? ''),
        ].join(','),
      );
    }

    return buffer.toString().trimRight();
  }

  String toJsonString() {
    final payload = {
      'summary': {
        'totalOrders': totalOrders,
        'activeOrders': activeOrders,
        'deliveredOrders': deliveredOrders,
        'totalFees': double.parse(totalFees.toStringAsFixed(2)),
        'averageFee': double.parse(averageFee.toStringAsFixed(2)),
        'statusBreakdown': {
          for (final entry in statusBreakdown.entries)
            entry.key.name: entry.value,
        },
      },
      'orders': orders.map((order) => order.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
