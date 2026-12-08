import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/delivery_order.dart';

class CourierServiceException implements Exception {
  const CourierServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Handles JSON persistence of delivery orders in [SharedPreferences].
class DeliveryLocalStorage {
  DeliveryLocalStorage({Future<SharedPreferences>? preferences})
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

/// Manages courier deliveries with local offline persistence and mock seed data.
class CourierService {
  CourierService({
    this.networkDelay = const Duration(milliseconds: 500),
    DeliveryLocalStorage? localStorage,
    Random? random,
  }) : _localStorage = localStorage ?? DeliveryLocalStorage(),
       _random = random ?? Random();

  final Duration networkDelay;
  final DeliveryLocalStorage _localStorage;
  final Random _random;

  List<DeliveryOrder> _buildInitialDemoOrders() {
    final now = DateTime.now();
    return [
      DeliveryOrder(
        id: 'ord-101',
        trackingCode: 'TRK-2601',
        recipientName: 'Aysel Mammadova',
        address: '28 May St, Building 14, Apt 5, Baku',
        status: DeliveryStatus.onTheWay,
        estimatedTime: '15 mins',
        fee: 4.50,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(minutes: 20)),
        notes: 'Call on arrival; gate code #4421.',
        statusHistory: [
          DeliveryHistoryEntry(
            status: DeliveryStatus.pending,
            timestamp: now.subtract(const Duration(hours: 2)),
            note: 'Order created',
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.pickedUp,
            timestamp: now.subtract(const Duration(hours: 1, minutes: 10)),
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.onTheWay,
            timestamp: now.subtract(const Duration(minutes: 20)),
          ),
        ],
      ),
      DeliveryOrder(
        id: 'ord-102',
        trackingCode: 'TRK-2602',
        recipientName: 'Elvin Aliyev',
        address: 'Nizami St 92, Office 304, Baku',
        status: DeliveryStatus.pending,
        estimatedTime: '45 mins',
        fee: 6.00,
        createdAt: now.subtract(const Duration(minutes: 45)),
        updatedAt: now.subtract(const Duration(minutes: 45)),
        notes: 'Leave with reception if recipient is in a meeting.',
        statusHistory: [
          DeliveryHistoryEntry(
            status: DeliveryStatus.pending,
            timestamp: now.subtract(const Duration(minutes: 45)),
            note: 'Order created',
          ),
        ],
      ),
      DeliveryOrder(
        id: 'ord-103',
        trackingCode: 'TRK-2603',
        recipientName: 'Nigar Hasanova',
        address: 'Heydar Aliyev Ave 105, Block B, Baku',
        status: DeliveryStatus.pickedUp,
        estimatedTime: '30 mins',
        fee: 5.20,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 30)),
        updatedAt: now.subtract(const Duration(minutes: 35)),
        notes: 'Fragile package — handle with care.',
        statusHistory: [
          DeliveryHistoryEntry(
            status: DeliveryStatus.pending,
            timestamp: now.subtract(const Duration(hours: 1, minutes: 30)),
            note: 'Order created',
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.pickedUp,
            timestamp: now.subtract(const Duration(minutes: 35)),
          ),
        ],
      ),
      DeliveryOrder(
        id: 'ord-104',
        trackingCode: 'TRK-2604',
        recipientName: 'Rashad Guliyev',
        address: 'Tbilisi Ave 49, Entrance 2, Baku',
        status: DeliveryStatus.delivered,
        estimatedTime: 'Delivered',
        fee: 3.80,
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 3)),
        statusHistory: [
          DeliveryHistoryEntry(
            status: DeliveryStatus.pending,
            timestamp: now.subtract(const Duration(hours: 5)),
            note: 'Order created',
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.pickedUp,
            timestamp: now.subtract(const Duration(hours: 4, minutes: 15)),
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.onTheWay,
            timestamp: now.subtract(const Duration(hours: 3, minutes: 30)),
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.delivered,
            timestamp: now.subtract(const Duration(hours: 3)),
            note: 'Handed directly to recipient',
          ),
        ],
      ),
      DeliveryOrder(
        id: 'ord-105',
        trackingCode: 'TRK-2605',
        recipientName: 'Leyla Karimova',
        address: 'Khatai District, Babek Ave 21, Baku',
        status: DeliveryStatus.pending,
        estimatedTime: '1 hour',
        fee: 7.50,
        createdAt: now.subtract(const Duration(minutes: 25)),
        updatedAt: now.subtract(const Duration(minutes: 25)),
        statusHistory: [
          DeliveryHistoryEntry(
            status: DeliveryStatus.pending,
            timestamp: now.subtract(const Duration(minutes: 25)),
            note: 'Order created',
          ),
        ],
      ),
      DeliveryOrder(
        id: 'ord-106',
        trackingCode: 'TRK-2606',
        recipientName: 'Tural Ismayilov',
        address: 'Yasamal District, Sharifzadeh St 118, Baku',
        status: DeliveryStatus.delivered,
        estimatedTime: 'Delivered',
        fee: 4.00,
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 4)),
        statusHistory: [
          DeliveryHistoryEntry(
            status: DeliveryStatus.pending,
            timestamp: now.subtract(const Duration(hours: 6)),
            note: 'Order created',
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.pickedUp,
            timestamp: now.subtract(const Duration(hours: 5, minutes: 10)),
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.onTheWay,
            timestamp: now.subtract(const Duration(hours: 4, minutes: 30)),
          ),
          DeliveryHistoryEntry(
            status: DeliveryStatus.delivered,
            timestamp: now.subtract(const Duration(hours: 4)),
          ),
        ],
      ),
    ];
  }

  Future<void> _simulateLatency([int divisor = 1]) async {
    if (networkDelay == Duration.zero) return;
    await Future<void>.delayed(
      Duration(milliseconds: networkDelay.inMilliseconds ~/ divisor),
    );
  }

  Future<List<DeliveryOrder>> _getOrSeedOrders() async {
    final stored = await _localStorage.loadOrders();
    if (stored != null) return stored;

    final demoOrders = _buildInitialDemoOrders();
    await _localStorage.saveOrders(demoOrders);
    return demoOrders;
  }

  String _generateUniqueTrackingCode(List<DeliveryOrder> existingOrders) {
    final existingCodes = existingOrders
        .map((order) => order.trackingCode)
        .toSet();
    for (var attempt = 0; attempt < 50; attempt++) {
      final number = 1000 + _random.nextInt(9000);
      final candidate = 'TRK-$number';
      if (!existingCodes.contains(candidate)) {
        return candidate;
      }
    }
    return 'TRK-${DateTime.now().millisecondsSinceEpoch % 100000}';
  }

  Future<List<DeliveryOrder>> fetchOrders({bool forceError = false}) async {
    await _simulateLatency();

    if (forceError) {
      throw const CourierServiceException(
        'Unable to reach courier dispatch server. Please try again.',
      );
    }

    final orders = await _getOrSeedOrders();
    return List<DeliveryOrder>.unmodifiable(orders);
  }

  Future<DeliveryOrder> createOrder({
    required String recipientName,
    required String address,
    required String estimatedTime,
    required double fee,
    String? notes,
  }) async {
    await _simulateLatency(2);

    final orders = await _getOrSeedOrders();
    final now = DateTime.now();
    final trimmedNotes = notes?.trim();

    final newOrder = DeliveryOrder(
      id: 'ord-${now.microsecondsSinceEpoch}',
      trackingCode: _generateUniqueTrackingCode(orders),
      recipientName: recipientName.trim(),
      address: address.trim(),
      status: DeliveryStatus.pending,
      estimatedTime: estimatedTime.trim(),
      fee: fee,
      createdAt: now,
      updatedAt: now,
      notes: (trimmedNotes == null || trimmedNotes.isEmpty)
          ? null
          : trimmedNotes,
      statusHistory: [
        DeliveryHistoryEntry(
          status: DeliveryStatus.pending,
          timestamp: now,
          note: 'Order created',
        ),
      ],
    );

    final updatedList = [newOrder, ...orders];
    await _localStorage.saveOrders(updatedList);
    return newOrder;
  }

  Future<DeliveryOrder> updateOrderStatus(
    String orderId,
    DeliveryStatus newStatus,
  ) async {
    await _simulateLatency(2);

    final orders = await _getOrSeedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw const CourierServiceException('Delivery order not found.');
    }

    final current = orders[index];
    if (!current.status.canTransitionTo(newStatus)) {
      throw CourierServiceException(
        'Invalid status transition from ${current.status.label} to ${newStatus.label}.',
      );
    }

    final now = DateTime.now();
    final updatedHistory = [
      ...current.statusHistory,
      DeliveryHistoryEntry(status: newStatus, timestamp: now),
    ];

    final updated = current.copyWith(
      status: newStatus,
      estimatedTime: newStatus == DeliveryStatus.delivered
          ? 'Delivered'
          : current.estimatedTime,
      updatedAt: now,
      statusHistory: List<DeliveryHistoryEntry>.unmodifiable(updatedHistory),
    );

    final updatedList = List<DeliveryOrder>.of(orders);
    updatedList[index] = updated;
    await _localStorage.saveOrders(updatedList);
    return updated;
  }

  Future<DeliveryOrder> updateOrderNotes(String orderId, String? notes) async {
    await _simulateLatency(3);

    final orders = await _getOrSeedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw const CourierServiceException('Delivery order not found.');
    }

    final trimmed = notes?.trim();
    final clearNotes = trimmed == null || trimmed.isEmpty;
    final updated = orders[index].copyWith(
      notes: clearNotes ? null : trimmed,
      clearNotes: clearNotes,
      updatedAt: DateTime.now(),
    );

    final updatedList = List<DeliveryOrder>.of(orders);
    updatedList[index] = updated;
    await _localStorage.saveOrders(updatedList);
    return updated;
  }

  Future<void> deleteOrder(String orderId) async {
    await _simulateLatency(2);

    final orders = await _getOrSeedOrders();
    final updatedList = orders.where((order) => order.id != orderId).toList();
    if (updatedList.length == orders.length) {
      throw const CourierServiceException('Delivery order not found.');
    }

    await _localStorage.saveOrders(updatedList);
  }

  Future<List<DeliveryOrder>> resetDemoData() async {
    await _simulateLatency(2);

    final demoOrders = _buildInitialDemoOrders();
    await _localStorage.saveOrders(demoOrders);
    return List<DeliveryOrder>.unmodifiable(demoOrders);
  }
}
