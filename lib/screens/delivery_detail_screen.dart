import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/delivery_order.dart';
import '../providers/delivery_provider.dart';
import '../widgets/status_badge.dart';

class DeliveryDetailScreen extends StatelessWidget {
  const DeliveryDetailScreen({super.key, required this.orderId});

  final String orderId;

  String _formatTimestamp(DateTime dateTime) {
    final local = dateTime.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute';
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

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Order ${order.trackingCode} updated to ${nextStatus.label}.'
              : 'Could not update delivery status.',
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Delivery?'),
        content: Text(
          'Are you sure you want to remove ${order.trackingCode} for ${order.recipientName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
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
          content: Text('Deleted delivery ${order.trackingCode}.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not delete delivery order.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeliveryProvider>();
    final order = provider.getOrderById(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Delivery Details')),
        body: const Center(child: Text('Delivery order not found.')),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final nextActionLabel = order.status.nextActionLabel;

    return Scaffold(
      appBar: AppBar(
        title: Text(order.trackingCode),
        actions: [
          IconButton(
            tooltip: 'Delete delivery',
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
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                color: scheme.surfaceContainerLow,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Current Status',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          StatusBadge(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _StatusTimeline(currentStatus: order.status),
                    ],
                  ),
                ),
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
                        'Order Information',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.qr_code_2_rounded,
                        label: 'Tracking Code',
                        value: order.trackingCode,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Recipient',
                        value: order.recipientName,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Delivery Address',
                        value: order.address,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.access_time_rounded,
                        label: 'Estimated Time',
                        value: order.estimatedTime,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Delivery Fee',
                        value: '\$${order.fee.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.event_note_outlined,
                        label: 'Created At',
                        value: _formatTimestamp(order.createdAt),
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.update_rounded,
                        label: 'Last Updated',
                        value: _formatTimestamp(order.updatedAt),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (nextActionLabel != null)
                FilledButton.icon(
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
                    provider.isUpdating ? 'Updating...' : nextActionLabel,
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
                      Text(
                        'This delivery has been completed.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: deliveryStatusColor(
                            DeliveryStatus.delivered,
                            scheme,
                          ),
                          fontWeight: FontWeight.w600,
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

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.currentStatus});

  final DeliveryStatus currentStatus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const steps = DeliveryStatus.values;

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isCompleted = index <= currentStatus.stepIndex;
        final isLast = index == steps.length - 1;
        final activeColor = deliveryStatusColor(currentStatus, scheme);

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
                    color: index < currentStatus.stepIndex
                        ? activeColor
                        : scheme.outlineVariant,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                step.label,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: step == currentStatus
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isCompleted
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      }),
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
