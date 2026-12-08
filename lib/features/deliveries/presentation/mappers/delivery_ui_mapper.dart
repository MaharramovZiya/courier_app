import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/delivery_order.dart';
import '../providers/delivery_provider.dart';

/// Maps delivery domain enums to theme-aware colors, pastel surfaces, icons, and labels.
abstract final class DeliveryUiMapper {
  static Color statusColor(DeliveryStatus status, ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    switch (status) {
      case DeliveryStatus.pending:
        return isDark ? const Color(0xFFFFB74D) : const Color(0xFFD97706);
      case DeliveryStatus.pickedUp:
        return isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D4AFF);
      case DeliveryStatus.onTheWay:
        return isDark ? const Color(0xFFF47299) : const Color(0xFFE63E6D);
      case DeliveryStatus.delivered:
        return isDark ? const Color(0xFF34D399) : const Color(0xFF0E9F6E);
    }
  }

  /// Soft pastel gradient pair for card hero banners and status accents.
  static List<Color> statusGradient(DeliveryStatus status, ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    switch (status) {
      case DeliveryStatus.pending:
        return isDark
            ? const [Color(0xFF2D2317), Color(0xFF221B14)]
            : const [Color(0xFFFFF4E3), Color(0xFFFFE4C4)];
      case DeliveryStatus.pickedUp:
        return isDark
            ? const [Color(0xFF241E3A), Color(0xFF1C182D)]
            : const [Color(0xFFF2EEFF), Color(0xFFE4DBFF)];
      case DeliveryStatus.onTheWay:
        return isDark
            ? const [Color(0xFF351B26), Color(0xFF27151E)]
            : const [Color(0xFFFFEBF1), Color(0xFFFFD6E3)];
      case DeliveryStatus.delivered:
        return isDark
            ? const [Color(0xFF142D24), Color(0xFF11221D)]
            : const [Color(0xFFE7F9F0), Color(0xFFD0F3E2)];
    }
  }

  static IconData statusIcon(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.pending:
        return Icons.schedule_rounded;
      case DeliveryStatus.pickedUp:
        return Icons.inventory_2_rounded;
      case DeliveryStatus.onTheWay:
        return Icons.local_shipping_rounded;
      case DeliveryStatus.delivered:
        return Icons.check_circle_rounded;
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
