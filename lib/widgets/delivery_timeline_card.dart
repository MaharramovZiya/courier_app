import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/delivery_order.dart';
import 'status_badge.dart';

String formatOrderTimestamp(DateTime dateTime) {
  final local = dateTime.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$year-$month-$day $hour:$minute';
}

class DeliveryTimelineCard extends StatelessWidget {
  const DeliveryTimelineCard({super.key, required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    const steps = DeliveryStatus.values;
    final activeColor = deliveryStatusColor(order.status, scheme);

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.currentStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: List.generate(steps.length, (index) {
                final step = steps[index];
                final isCompleted = index <= order.status.stepIndex;
                final isLast = index == steps.length - 1;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted
                                ? activeColor
                                : scheme.surfaceContainerHighest,
                          ),
                          child: Icon(
                            isCompleted ? Icons.check_rounded : Icons.circle,
                            size: isCompleted ? 14 : 8,
                            color: isCompleted
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 24,
                            color: index < order.status.stepIndex
                                ? activeColor
                                : scheme.outlineVariant,
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.statusLabel(step),
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: step == order.status
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isCompleted
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
            if (order.statusHistory.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                l10n.activityHistory,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ...order.statusHistory.reversed.map((entry) {
                final entryStatusLabel = l10n.statusLabel(entry.status);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        deliveryStatusIcon(entry.status),
                        size: 16,
                        color: deliveryStatusColor(entry.status, scheme),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.note != null
                                  ? '$entryStatusLabel — ${entry.note}'
                                  : entryStatusLabel,
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              formatOrderTimestamp(entry.timestamp),
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
