import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/app_card.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';
import 'parcel_illustration.dart';
import 'status_badge.dart';

/// Displays pastel hero status header, horizontal step tracker, and activity log.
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
    final gradientColors = DeliveryUiMapper.statusGradient(
      order.status,
      scheme,
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pastel hero banner
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.currentStatus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      StatusBadge(
                        status: order.status,
                        elevatedOnBanner: true,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                order.estimatedTime,
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.payments_outlined,
                                size: 14,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                Formatters.currency(order.fee),
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ParcelIllustration(color: activeColor, size: 64),
              ],
            ),
          ),

          // Horizontal 4-step milestone tracker
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(steps.length, (index) {
                    final step = steps[index];
                    final isCompleted = index <= order.status.stepIndex;
                    final isCurrent = step == order.status;
                    final isFirst = index == 0;
                    final isLast = index == steps.length - 1;

                    return Expanded(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 3,
                                  color: isFirst
                                      ? Colors.transparent
                                      : (index <= order.status.stepIndex
                                            ? activeColor
                                            : scheme.surfaceContainerHighest),
                                ),
                              ),
                              Container(
                                width: isCurrent ? 26 : 22,
                                height: isCurrent ? 26 : 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted
                                      ? activeColor
                                      : scheme.surfaceContainerHighest,
                                  boxShadow: isCurrent
                                      ? [
                                          BoxShadow(
                                            color: activeColor.withValues(
                                              alpha: 0.32,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Icon(
                                  isCompleted
                                      ? Icons.check_rounded
                                      : Icons.circle,
                                  size: isCompleted ? 14 : 7,
                                  color: isCompleted
                                      ? Colors.white
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 3,
                                  color: isLast
                                      ? Colors.transparent
                                      : (index < order.status.stepIndex
                                            ? activeColor
                                            : scheme.surfaceContainerHighest),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Text(
                              DeliveryUiMapper.statusLabel(step, l10n),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: isCurrent
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isCompleted
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                if (order.statusHistory.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 14),
                  Text(
                    l10n.activityHistory,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...order.statusHistory.reversed.map((entry) {
                    final entryLabel = DeliveryUiMapper.statusLabel(
                      entry.status,
                      l10n,
                    );
                    final entryColor = DeliveryUiMapper.statusColor(
                      entry.status,
                      scheme,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: entryColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              DeliveryUiMapper.statusIcon(entry.status),
                              size: 15,
                              color: entryColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.note != null
                                      ? '$entryLabel — ${entry.note}'
                                      : entryLabel,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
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
          ),
        ],
      ),
    );
  }
}
