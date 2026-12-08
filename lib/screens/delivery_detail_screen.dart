import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/delivery_order.dart';
import '../providers/delivery_provider.dart';
import '../widgets/delivery_notes_card.dart';
import '../widgets/delivery_timeline_card.dart';
import '../widgets/status_badge.dart';

class DeliveryDetailScreen extends StatelessWidget {
  const DeliveryDetailScreen({super.key, required this.orderId});

  final String orderId;

  Future<void> _handleAdvanceStatus(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final nextStatus = order.status.nextStatus;
    if (nextStatus == null) return;

    final updated = await provider.advanceOrderStatus(order.id);
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? l10n.orderUpdatedTo(order.trackingCode, nextStatus)
              : l10n.statusUpdateFailed,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _editNotes(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => _EditNotesDialog(initialNotes: order.notes ?? ''),
    );

    if (result == null || !context.mounted) return;

    final saved = await provider.updateOrderNotes(order.id, result);
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(saved ? l10n.notesSaved : l10n.notesSaveFailed),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleDuplicateOrder(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final duplicated = await provider.duplicateOrder(order.id);
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          duplicated != null
              ? l10n.duplicatedAs(duplicated.trackingCode)
              : l10n.duplicateFailed,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmDeleteOrder(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteDeliveryTitle),
        content: Text(
          l10n.deleteDeliveryBody(order.trackingCode, order.recipientName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final deleted = await provider.deleteOrder(order.id);
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (deleted) {
      Navigator.of(context).pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.deletedDelivery(order.trackingCode)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.deleteFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeliveryProvider>();
    final order = provider.getOrderById(orderId);
    final l10n = AppLocalizations.of(context);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.deliveryDetails)),
        body: Center(child: Text(l10n.orderNotFound)),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final nextActionLabel = l10n.nextActionLabel(order.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(order.trackingCode),
        actions: [
          IconButton(
            tooltip: l10n.duplicateDelivery,
            onPressed: provider.isUpdating
                ? null
                : () => _handleDuplicateOrder(context, provider, order),
            icon: const Icon(Icons.copy_all_rounded),
          ),
          IconButton(
            tooltip: l10n.deleteDelivery,
            onPressed: provider.isUpdating
                ? null
                : () => _confirmDeleteOrder(context, provider, order),
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              DeliveryTimelineCard(order: order),
              const SizedBox(height: 16),
              DeliveryNotesCard(
                notes: order.notes,
                isUpdating: provider.isUpdating,
                onEditNotes: () => _editNotes(context, provider, order),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: scheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.orderInformation,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.qr_code_2_rounded,
                        label: l10n.trackingCode,
                        value: order.trackingCode,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: l10n.recipient,
                        value: order.recipientName,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: l10n.deliveryAddress,
                        value: order.address,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.access_time_rounded,
                        label: l10n.estimatedTime,
                        value: order.estimatedTime,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: l10n.deliveryFee,
                        value: '\$${order.fee.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.event_note_outlined,
                        label: l10n.createdAt,
                        value: formatOrderTimestamp(order.createdAt),
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.update_rounded,
                        label: l10n.lastUpdated,
                        value: formatOrderTimestamp(order.updatedAt),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (nextActionLabel != null)
                Semantics(
                  button: true,
                  label: nextActionLabel,
                  child: FilledButton.icon(
                    onPressed: provider.isUpdating
                        ? null
                        : () => _handleAdvanceStatus(context, provider, order),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: provider.isUpdating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      provider.isUpdating ? l10n.updating : nextActionLabel,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.green.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: deliveryStatusColor(
                          DeliveryStatus.delivered,
                          scheme,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.deliveryCompleted,
                          style: textTheme.bodyMedium?.copyWith(
                            color: deliveryStatusColor(
                              DeliveryStatus.delivered,
                              scheme,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditNotesDialog extends StatefulWidget {
  const _EditNotesDialog({required this.initialNotes});

  final String initialNotes;

  @override
  State<_EditNotesDialog> createState() => _EditNotesDialogState();
}

class _EditNotesDialogState extends State<_EditNotesDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.deliveryNotes),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.noNotesPlaceholder,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
