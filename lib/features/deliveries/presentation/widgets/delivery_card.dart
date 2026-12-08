import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/app_card.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';
import 'parcel_illustration.dart';
import 'status_badge.dart';

/// Modern courier delivery card with pastel status hero header, isometric parcel
/// artwork, 4-stage progress bar, and optional quick-advance action.
class DeliveryCard extends StatelessWidget {
  const DeliveryCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onQuickAdvance,
    this.isUpdating = false,
  });

  final DeliveryOrder order;
  final VoidCallback onTap;
  final VoidCallback? onQuickAdvance;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final statusText = DeliveryUiMapper.statusLabel(order.status, l10n);
    final statusColor = DeliveryUiMapper.statusColor(order.status, scheme);
    final gradientColors = DeliveryUiMapper.statusGradient(
      order.status,
      scheme,
    );
    final nextStatus = order.status.nextStatus;

    return Semantics(
      container: true,
      button: true,
      label:
          '${order.trackingCode}, ${order.recipientName}, $statusText, ${Formatters.currency(order.fee)}',
      hint: l10n.deliveryDetails,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pastel gradient hero band with tracking code, status & 3D parcel
            Container(
              padding: const EdgeInsets.fromLTRB(16, 11, 14, 11),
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
                          order.trackingCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        StatusBadge(
                          status: order.status,
                          elevatedOnBanner: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ParcelIllustration(color: statusColor, size: 46),
                ],
              ),
            ),

            // Details body
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          order.recipientName,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            order.address,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 4-step compact horizontal progress bar
                  _MiniStepProgress(
                    currentStep: order.status.stepIndex,
                    totalSteps: DeliveryStatus.values.length,
                    activeColor: statusColor,
                  ),
                  const SizedBox(height: 14),

                  // Footer: ETA + Fee
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                order.estimatedTime,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          Formatters.currency(order.fee),
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (onQuickAdvance != null && nextStatus != null) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Semantics(
                        button: true,
                        label:
                            '${order.trackingCode}: ${l10n.quickNextLabel(DeliveryUiMapper.statusLabel(nextStatus, l10n))}',
                        child: TextButton.icon(
                          onPressed: isUpdating ? null : onQuickAdvance,
                          style: TextButton.styleFrom(
                            backgroundColor: isDark
                                ? statusColor.withValues(alpha: 0.16)
                                : scheme.primary.withValues(alpha: 0.06),
                            foregroundColor: isDark
                                ? statusColor
                                : scheme.primary,
                            visualDensity: VisualDensity.compact,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(Icons.bolt_rounded, size: 16),
                          label: Text(
                            l10n.quickNextLabel(
                              DeliveryUiMapper.statusLabel(nextStatus, l10n),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark ? statusColor : scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStepProgress extends StatelessWidget {
  const _MiniStepProgress({
    required this.currentStep,
    required this.totalSteps,
    required this.activeColor,
  });

  final int currentStep;
  final int totalSteps;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: List.generate(totalSteps, (index) {
        final isReached = index <= currentStep;
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: index == totalSteps - 1 ? 0 : 6),
            decoration: BoxDecoration(
              color: isReached
                  ? activeColor
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}
