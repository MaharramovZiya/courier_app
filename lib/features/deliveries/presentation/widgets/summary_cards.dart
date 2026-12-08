import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/components/metric_tile.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';

/// Top summary KPI row showing Total, Active, and Delivered delivery counts.
class SummaryCards extends StatelessWidget {
  const SummaryCards({
    super.key,
    required this.totalCount,
    required this.activeCount,
    required this.deliveredCount,
  });

  final int totalCount;
  final int activeCount;
  final int deliveredCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final valueStyle = textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Row(
      children: [
        Expanded(
          child: MetricTile(
            label: l10n.totalLabel,
            value: '$totalCount',
            icon: Icons.receipt_long_rounded,
            accentColor: scheme.primary,
            valueStyle: valueStyle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: MetricTile(
            label: l10n.activeLabel,
            value: '$activeCount',
            icon: Icons.delivery_dining_rounded,
            accentColor: DeliveryUiMapper.statusColor(
              DeliveryStatus.pending,
              scheme,
            ),
            valueStyle: valueStyle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: MetricTile(
            label: l10n.deliveredLabel,
            value: '$deliveredCount',
            icon: Icons.task_alt_rounded,
            accentColor: DeliveryUiMapper.statusColor(
              DeliveryStatus.delivered,
              scheme,
            ),
            valueStyle: valueStyle,
          ),
        ),
      ],
    );
  }
}
