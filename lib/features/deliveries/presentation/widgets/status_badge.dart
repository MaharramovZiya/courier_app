import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';

/// Compact pill status badge for a [DeliveryStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.elevatedOnBanner = false,
  });

  final DeliveryStatus status;
  final bool elevatedOnBanner;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final color = DeliveryUiMapper.statusColor(status, scheme);
    final label = DeliveryUiMapper.statusLabel(
      status,
      AppLocalizations.of(context),
    );

    final bgColor = elevatedOnBanner
        ? (isDark
              ? scheme.surfaceContainerLowest.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.90))
        : color.withValues(alpha: isDark ? 0.16 : 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: elevatedOnBanner ? 0.22 : 0.30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(DeliveryUiMapper.statusIcon(status), size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
