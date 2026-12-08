import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/app_card.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';
import 'status_badge.dart';

/// Displays delivery step progression and chronological activity history.
class DeliveryTimelineCard extends StatelessWidget {
  const DeliveryTimelineCard({super.key, required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    const steps = DeliveryStatus.values;
    final activeColor = DeliveryUiMapper.statusColor(order.status, scheme);

    return AppCard(
      backgroundColor: scheme.surfaceContainerLow,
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
                        DeliveryUiMapper.statusLabel(step, l10n),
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
              final entryLabel = DeliveryUiMapper.statusLabel(
                entry.status,
                l10n,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      DeliveryUiMapper.statusIcon(entry.status),
                      size: 16,
                      color: DeliveryUiMapper.statusColor(entry.status, scheme),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.note != null
                                ? '$entryLabel — ${entry.note}'
                                : entryLabel,
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            Formatters.timestamp(entry.timestamp),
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
    );
  }
}
