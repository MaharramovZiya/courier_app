import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/components/confirm_dialog.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';
import '../providers/delivery_provider.dart';
import '../widgets/delivery_info_card.dart';
import '../widgets/delivery_notes_card.dart';
import '../widgets/delivery_timeline_card.dart';
import '../widgets/edit_notes_dialog.dart';

/// Detail screen composing timeline, notes, order metadata, and status actions.
class DeliveryDetailScreen extends StatelessWidget {
  const DeliveryDetailScreen({super.key, required this.orderId});

  final String orderId;

  void _showSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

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
    _showSnackBar(
      context,
      updated
          ? l10n.orderUpdatedTo(
              order.trackingCode,
              DeliveryUiMapper.statusLabel(nextStatus, l10n),
            )
          : l10n.statusUpdateFailed,
    );
  }

  Future<void> _editNotes(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => EditNotesDialog(initialNotes: order.notes ?? ''),
    );

    if (result == null || !context.mounted) return;

    final saved = await provider.updateOrderNotes(order.id, result);
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);
    _showSnackBar(context, saved ? l10n.notesSaved : l10n.notesSaveFailed);
  }

  Future<void> _handleDuplicateOrder(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final duplicated = await provider.duplicateOrder(order.id);
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);
    _showSnackBar(
      context,
      duplicated != null
          ? l10n.duplicatedAs(duplicated.trackingCode)
          : l10n.duplicateFailed,
    );
  }

  Future<void> _confirmDeleteOrder(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.deleteDeliveryTitle,
      message: l10n.deleteDeliveryBody(order.trackingCode, order.recipientName),
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.delete,
      isDestructive: true,
    );

    if (!confirmed || !context.mounted) return;

    final deleted = await provider.deleteOrder(order.id);
    if (!context.mounted) return;

    if (deleted) {
      Navigator.of(context).pop();
      _showSnackBar(context, l10n.deletedDelivery(order.trackingCode));
    } else {
      _showSnackBar(context, l10n.deleteFailed);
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
    final nextActionLabel = DeliveryUiMapper.nextActionLabel(
      order.status,
      l10n,
    );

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
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxDetailWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              DeliveryTimelineCard(order: order),
              const SizedBox(height: 16),
              DeliveryNotesCard(
                notes: order.notes,
                isUpdating: provider.isUpdating,
                onEditNotes: () => _editNotes(context, provider, order),
              ),
              const SizedBox(height: 16),
              DeliveryInfoCard(order: order),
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
                      minimumSize: const Size.fromHeight(54),
                      shape: const StadiumBorder(),
                    ),
                    icon: provider.isUpdating
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: scheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      provider.isUpdating ? l10n.updating : nextActionLabel,
                    ),
                  ),
                )
              else
                _CompletedBanner(
                  message: l10n.deliveryCompleted,
                  color: DeliveryUiMapper.statusColor(
                    DeliveryStatus.delivered,
                    scheme,
                  ),
                  textTheme: textTheme,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletedBanner extends StatelessWidget {
  const _CompletedBanner({
    required this.message,
    required this.color,
    required this.textTheme,
  });

  final String message;
  final Color color;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_rounded, color: color),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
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
