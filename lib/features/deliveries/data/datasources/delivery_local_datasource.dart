import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/delivery_order.dart';

/// Local JSON persistence data source backed by [SharedPreferences].
class DeliveryLocalDataSource {
  DeliveryLocalDataSource({Future<SharedPreferences>? preferences})
    : _preferencesFuture = preferences ?? SharedPreferences.getInstance();

  static const String storageKey = 'courier_app_delivery_orders_v1';

  final Future<SharedPreferences> _preferencesFuture;

  Future<List<DeliveryOrder>?> loadOrders() async {
    final prefs = await _preferencesFuture;
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .map(
            (item) =>
                DeliveryOrder.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveOrders(List<DeliveryOrder> orders) async {
    final prefs = await _preferencesFuture;
    final encoded = jsonEncode(orders.map((order) => order.toJson()).toList());
    await prefs.setString(storageKey, encoded);
  }

  Future<void> clear() async {
    final prefs = await _preferencesFuture;
    await prefs.remove(storageKey);
  }
}
