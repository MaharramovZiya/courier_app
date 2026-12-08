import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/delivery_order.dart';
import '../providers/delivery_provider.dart';

/// Maps delivery domain enums to theme-aware colors, icons, and localized labels.
abstract final class DeliveryUiMapper {
  static Color statusColor(DeliveryStatus status, ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    switch (status) {
      case DeliveryStatus.pending:
        return isDark ? Colors.orange.shade300 : Colors.orange.shade700;
      case DeliveryStatus.pickedUp:
        return scheme.primary;
      case DeliveryStatus.onTheWay:
        return isDark ? Colors.teal.shade300 : Colors.teal.shade700;
      case DeliveryStatus.delivered:
        return isDark ? Colors.green.shade300 : Colors.green.shade700;
    }
  }

  static IconData statusIcon(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return Icons.schedule_rounded;
      case DeliveryStatus.pickedUp:
        return Icons.inventory_2_outlined;
      case DeliveryStatus.onTheWay:
        return Icons.local_shipping_outlined;
      case DeliveryStatus.delivered:
        return Icons.check_circle_outline_rounded;
    }
  }

  static String statusLabel(DeliveryStatus status, AppLocalizations l10n) {
    switch (status) {
      case DeliveryStatus.pending:
        return l10n.statusPending;
      case DeliveryStatus.pickedUp:
        return l10n.statusPickedUp;
      case DeliveryStatus.onTheWay:
        return l10n.statusOnTheWay;
      case DeliveryStatus.delivered:
        return l10n.statusDelivered;
    }
  }

  static String? nextActionLabel(DeliveryStatus status, AppLocalizations l10n) {
    switch (status) {
      case DeliveryStatus.pending:
        return l10n.actionMarkPickedUp;
      case DeliveryStatus.pickedUp:
        return l10n.actionStartDelivery;
      case DeliveryStatus.onTheWay:
        return l10n.actionMarkDelivered;
      case DeliveryStatus.delivered:
        return null;
    }
  }

  static String filterLabel(DeliveryFilter filter, AppLocalizations l10n) {
    switch (filter) {
      case DeliveryFilter.all:
        return l10n.filterAll;
      case DeliveryFilter.active:
        return l10n.filterActive;
      case DeliveryFilter.delivered:
        return l10n.filterDelivered;
      case DeliveryFilter.highFee:
        return l10n.filterHighFee;
    }
  }

  static String sortLabel(DeliverySortOption option, AppLocalizations l10n) {
    switch (option) {
      case DeliverySortOption.newestFirst:
        return l10n.sortNewestFirst;
      case DeliverySortOption.highestFee:
        return l10n.sortHighestFee;
      case DeliverySortOption.statusPriority:
        return l10n.sortStatusPriority;
    }
  }
}
