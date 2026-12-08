import 'dart:convert';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/delivery_order.dart';

/// Strict schema and field validator for JSON delivery backups.
abstract final class DeliveryBackupValidator {
  static List<DeliveryOrder> parseAndValidate(String rawJson) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const AppFailure('Backup JSON cannot be empty.');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      throw const AppFailure('Malformed JSON format. Please paste valid JSON.');
    }

    final List<dynamic> rawList;
    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map && decoded['orders'] is List) {
      rawList = decoded['orders'] as List<dynamic>;
    } else {
      throw const AppFailure(
        'Invalid backup schema: expected a JSON list or an object with an "orders" list.',
      );
    }

    if (rawList.isEmpty) {
      throw const AppFailure('Backup contains no delivery orders to restore.');
    }

    final validStatusNames = DeliveryStatus.values.map((s) => s.name).toSet();
    final seenIds = <String>{};
    final seenCodes = <String>{};
    final parsedOrders = <DeliveryOrder>[];

    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map) {
        throw AppFailure(
          'Invalid order entry at index $i: expected a JSON object.',
        );
      }

      final map = Map<String, dynamic>.from(item);
      final id = _requireNonEmptyString(map, 'id', i);
      final trackingCode = _requireNonEmptyString(map, 'trackingCode', i);
      _requireNonEmptyString(map, 'recipientName', i);
      _requireNonEmptyString(map, 'address', i);
      _requireNonEmptyString(map, 'estimatedTime', i);

      final statusRaw = map['status'];
      if (statusRaw is! String || !validStatusNames.contains(statusRaw)) {
        throw AppFailure('Invalid status "$statusRaw" at index $i.');
      }

      final feeRaw = map['fee'];
      if (feeRaw is! num || !feeRaw.isFinite || feeRaw <= 0) {
        throw AppFailure('Invalid fee at index $i: must be a positive number.');
      }

      if (!seenIds.add(id)) {
        throw AppFailure('Duplicate order id "$id" in backup.');
      }
      if (!seenCodes.add(trackingCode)) {
        throw AppFailure('Duplicate tracking code "$trackingCode" in backup.');
      }

      parsedOrders.add(DeliveryOrder.fromJson(map));
    }

    return List<DeliveryOrder>.unmodifiable(parsedOrders);
  }

  static String _requireNonEmptyString(
    Map<String, dynamic> map,
    String field,
    int index,
  ) {
    final value = map[field];
    if (value is! String || value.trim().isEmpty) {
      throw AppFailure('Missing or empty "$field" field at index $index.');
    }
    return value.trim();
  }
}
