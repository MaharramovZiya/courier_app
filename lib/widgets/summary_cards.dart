import 'package:flutter/material.dart';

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
    final isDark = scheme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: _SummaryCardItem(
            label: 'Total',
            value: totalCount,
            icon: Icons.receipt_long_rounded,
            accentColor: scheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCardItem(
            label: 'Active',
            value: activeCount,
            icon: Icons.delivery_dining_rounded,
            accentColor: isDark
                ? Colors.orange.shade300
                : Colors.orange.shade700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCardItem(
            label: 'Delivered',
            value: deliveredCount,
            icon: Icons.task_alt_rounded,
            accentColor: isDark ? Colors.green.shade300 : Colors.green.shade700,
          ),
        ),
      ],
    );
  }
}

class _SummaryCardItem extends StatelessWidget {
  const _SummaryCardItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: accentColor),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
