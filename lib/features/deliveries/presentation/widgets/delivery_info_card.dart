import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/app_card.dart';
import '../../domain/entities/delivery_order.dart';

/// Displays structured metadata and timestamps for a [DeliveryOrder].
class DeliveryInfoCard extends StatelessWidget {
  const DeliveryInfoCard({super.key, required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.orderInformation,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.qr_code_2_rounded,
            label: l10n.trackingCode,
            value: order.trackingCode,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.person_rounded,
            label: l10n.recipient,
            value: order.recipientName,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.location_on_rounded,
            label: l10n.deliveryAddress,
            value: order.address,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.schedule_rounded,
            label: l10n.estimatedTime,
            value: order.estimatedTime,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.payments_rounded,
            label: l10n.deliveryFee,
            value: Formatters.currency(order.fee),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.event_note_rounded,
            label: l10n.createdAt,
            value: Formatters.timestamp(order.createdAt),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.update_rounded,
            label: l10n.lastUpdated,
            value: Formatters.timestamp(order.updatedAt),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: scheme.secondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
