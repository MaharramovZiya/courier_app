import 'package:flutter/material.dart';

import '../models/delivery_order.dart';

Color deliveryStatusColor(DeliveryStatus status, ColorScheme scheme) {
  switch (status) {
    case DeliveryStatus.pending:
      return Colors.orange.shade700;
    case DeliveryStatus.pickedUp:
      return scheme.primary;
    case DeliveryStatus.onTheWay:
      return Colors.teal.shade700;
    case DeliveryStatus.delivered:
      return Colors.green.shade700;
  }
}

IconData deliveryStatusIcon(DeliveryStatus status) {
  switch (status) {
    case DeliveryStatus.pending:
      return Icons.schedule_rounded;
    case DeliveryStatus.pickedUp:
      return Icons.inventory_2_outlined;
    case DeliveryStatus.onTheWay:
      return Icons.local_shipping_outlined;
    case DeliveryStatus.delivered:
      return Icons.check_circle_outline_rounded;
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final DeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = deliveryStatusColor(status, Theme.of(context).colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            deliveryStatusIcon(status),
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
