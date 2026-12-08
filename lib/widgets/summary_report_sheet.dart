import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/delivery_order.dart';
import '../models/delivery_summary.dart';
import 'status_badge.dart';

class SummaryReportSheet extends StatelessWidget {
  const SummaryReportSheet({super.key, required this.summary});

  final DeliverySummary summary;

  Future<void> _copyToClipboard(
    BuildContext context,
    String content,
    String label,
  ) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!context.mounted) return;
    Navigator.of(context).pop(label);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Operational Summary',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close summary',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Total Fees',
                    value: '\$${summary.totalFees.toStringAsFixed(2)}',
                    icon: Icons.account_balance_wallet_outlined,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Average Fee',
                    value: '\$${summary.averageFee.toStringAsFixed(2)}',
                    icon: Icons.show_chart_rounded,
                    color: scheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Active',
                    value: '${summary.activeOrders} / ${summary.totalOrders}',
                    icon: Icons.local_shipping_outlined,
                    color: deliveryStatusColor(DeliveryStatus.pending, scheme),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Delivered',
                    value:
                        '${summary.deliveredOrders} / ${summary.totalOrders}',
                    icon: Icons.check_circle_outline_rounded,
                    color: deliveryStatusColor(
                      DeliveryStatus.delivered,
                      scheme,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Status Breakdown',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            ...DeliveryStatus.values.map((status) {
              final count = summary.statusBreakdown[status] ?? 0;
              final ratio = summary.totalOrders == 0
                  ? 0.0
                  : count / summary.totalOrders;
              final color = deliveryStatusColor(status, scheme);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          deliveryStatusIcon(status),
                          size: 16,
                          color: color,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            status.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '$count',
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        color: color,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Export Summary',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => _copyToClipboard(
                    context,
                    summary.toFormattedText(),
                    'Summary report',
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy Report'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _copyToClipboard(context, summary.toCsv(), 'CSV export'),
                  icon: const Icon(Icons.table_chart_outlined, size: 18),
                  label: const Text('Copy CSV'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _copyToClipboard(
                    context,
                    summary.toJsonString(),
                    'JSON export',
                  ),
                  icon: const Icon(Icons.data_object_rounded, size: 18),
                  label: const Text('Copy JSON'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
