import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/delivery_order.dart';
import '../models/delivery_summary.dart';
import '../providers/delivery_provider.dart';
import 'status_badge.dart';

class SummarySheetResult {
  const SummarySheetResult.exported(this.exportedLabel) : importedCount = null;
  const SummarySheetResult.imported(this.importedCount) : exportedLabel = null;

  final String? exportedLabel;
  final int? importedCount;
}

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
      builder: (_) => _ImportJsonDialog(provider: provider),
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
                  child: _MetricTile(
                    label: l10n.totalFees,
                    value: '\$${summary.totalFees.toStringAsFixed(2)}',
                    icon: Icons.account_balance_wallet_outlined,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: l10n.averageFee,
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
                    label: l10n.activeLabel,
                    value: '${summary.activeOrders} / ${summary.totalOrders}',
                    icon: Icons.local_shipping_outlined,
                    color: deliveryStatusColor(DeliveryStatus.pending, scheme),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: l10n.deliveredLabel,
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
                            l10n.statusLabel(status),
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

class _ImportJsonDialog extends StatefulWidget {
  const _ImportJsonDialog({required this.provider});

  final DeliveryProvider provider;

  @override
  State<_ImportJsonDialog> createState() => _ImportJsonDialogState();
}

class _ImportJsonDialogState extends State<_ImportJsonDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isRestoring = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text;
    if (text != null && text.isNotEmpty) {
      setState(() {
        _controller.text = text;
        _errorText = null;
      });
    }
  }

  Future<void> _restore() async {
    if (_isRestoring) return;
    setState(() {
      _isRestoring = true;
      _errorText = null;
    });

    final count = await widget.provider.importBackupJson(_controller.text);
    if (!mounted) return;

    if (count == null) {
      setState(() {
        _isRestoring = false;
        _errorText = widget.provider.errorMessage ?? 'Invalid backup JSON.';
      });
      return;
    }

    Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.restoreJsonTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: l10n.restoreJsonHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _isRestoring ? null : _pasteClipboard,
                  icon: const Icon(Icons.content_paste_rounded, size: 16),
                  label: Text(l10n.pasteFromClipboard),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 6),
                Text(
                  _errorText!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isRestoring ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isRestoring ? null : _restore,
          child: Text(_isRestoring ? l10n.updating : l10n.restoreAction),
        ),
      ],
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

    return Semantics(
      label: '$label: $value',
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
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
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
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
      ),
    );
  }
}
