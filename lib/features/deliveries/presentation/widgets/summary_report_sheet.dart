import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/metric_tile.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/delivery_summary.dart';
import '../mappers/delivery_ui_mapper.dart';
import '../providers/delivery_provider.dart';
import 'import_json_dialog.dart';

class SummarySheetResult {
  const SummarySheetResult.exported(this.exportedLabel) : importedCount = null;
  const SummarySheetResult.imported(this.importedCount) : exportedLabel = null;

  final String? exportedLabel;
  final int? importedCount;
}

/// Modal bottom sheet showing operational KPIs, status breakdown, and export/restore controls.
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
    Navigator.of(context).pop(SummarySheetResult.exported(label));
  }

  Future<void> _openImportDialog(BuildContext context) async {
    final provider = context.read<DeliveryProvider>();
    final importedCount = await showDialog<int?>(
      context: context,
      builder: (_) => ImportJsonDialog(provider: provider),
    );

    if (!context.mounted || importedCount == null) return;
    Navigator.of(context).pop(SummarySheetResult.imported(importedCount));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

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
                    l10n.operationalSummary,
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
                  child: MetricTile(
                    label: l10n.totalFees,
                    value: Formatters.currency(summary.totalFees),
                    icon: Icons.account_balance_wallet_rounded,
                    accentColor: scheme.secondary,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MetricTile(
                    label: l10n.averageFee,
                    value: Formatters.currency(summary.averageFee),
                    icon: Icons.show_chart_rounded,
                    accentColor: scheme.tertiary,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    label: l10n.activeLabel,
                    value: '${summary.activeOrders} / ${summary.totalOrders}',
                    icon: Icons.local_shipping_outlined,
                    accentColor: DeliveryUiMapper.statusColor(
                      DeliveryStatus.pending,
                      scheme,
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MetricTile(
                    label: l10n.deliveredLabel,
                    value:
                        '${summary.deliveredOrders} / ${summary.totalOrders}',
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: DeliveryUiMapper.statusColor(
                      DeliveryStatus.delivered,
                      scheme,
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.statusBreakdown,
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
              final color = DeliveryUiMapper.statusColor(status, scheme);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          DeliveryUiMapper.statusIcon(status),
                          size: 16,
                          color: color,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            DeliveryUiMapper.statusLabel(status, l10n),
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
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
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
              l10n.exportAndBackup,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Semantics(
                  button: true,
                  label: l10n.copyReport,
                  child: FilledButton.icon(
                    onPressed: () => _copyToClipboard(
                      context,
                      summary.toFormattedText(),
                      l10n.summaryReportLabel,
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(l10n.copyReport),
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.copyCsv,
                  child: OutlinedButton.icon(
                    onPressed: () => _copyToClipboard(
                      context,
                      summary.toCsv(),
                      l10n.csvExportLabel,
                    ),
                    icon: const Icon(Icons.table_chart_outlined, size: 18),
                    label: Text(l10n.copyCsv),
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.copyJson,
                  child: OutlinedButton.icon(
                    onPressed: () => _copyToClipboard(
                      context,
                      summary.toJsonString(),
                      l10n.jsonBackupLabel,
                    ),
                    icon: const Icon(Icons.data_object_rounded, size: 18),
                    label: Text(l10n.copyJson),
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.restoreJson,
                  child: OutlinedButton.icon(
                    onPressed: () => _openImportDialog(context),
                    icon: const Icon(Icons.upload_file_rounded, size: 18),
                    label: Text(l10n.restoreJson),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
