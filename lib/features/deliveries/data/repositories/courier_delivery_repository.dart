import 'dart:async';
import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/repositories/delivery_repository.dart';
import '../datasources/delivery_demo_seed.dart';
import '../datasources/delivery_local_datasource.dart';
import '../validators/delivery_backup_validator.dart';

/// Concrete [DeliveryRepository] combining local persistence, seed data, and backup validation.
class CourierDeliveryRepository implements DeliveryRepository {
  CourierDeliveryRepository({
    this.networkDelay = AppConstants.defaultNetworkDelay,
    DeliveryLocalDataSource? localDataSource,
    Random? random,
  }) : _localDataSource = localDataSource ?? DeliveryLocalDataSource(),
       _random = random ?? Random();

  final Duration networkDelay;
  final DeliveryLocalDataSource _localDataSource;
  final Random _random;

  Future<void> _simulateLatency([int divisor = 1]) async {
    if (networkDelay == Duration.zero) return;
    await Future<void>.delayed(
      Duration(milliseconds: networkDelay.inMilliseconds ~/ divisor),
    );
  }

  Future<List<DeliveryOrder>> _getOrSeedOrders() async {
    final stored = await _localDataSource.loadOrders();
    if (stored != null) return stored;

    final demoOrders = DeliveryDemoSeed.build();
    await _localDataSource.saveOrders(demoOrders);
    return demoOrders;
  }

  String _generateUniqueTrackingCode(List<DeliveryOrder> existingOrders) {
    final existingCodes = existingOrders
        .map((order) => order.trackingCode)
        .toSet();
    for (var attempt = 0; attempt < 50; attempt++) {
      final candidate = 'TRK-${1000 + _random.nextInt(9000)}';
      if (!existingCodes.contains(candidate)) return candidate;
    }
    return 'TRK-${DateTime.now().millisecondsSinceEpoch % 100000}';
  }

  @override
  Future<List<DeliveryOrder>> fetchOrders({bool forceError = false}) async {
    await _simulateLatency();

    if (forceError) {
      throw const AppFailure(
        'Unable to reach courier dispatch server. Please try again.',
      );
    }

    final orders = await _getOrSeedOrders();
    return List<DeliveryOrder>.unmodifiable(orders);
  }

  @override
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

    await _localDataSource.saveOrders([newOrder, ...orders]);
    return newOrder;
  }

  @override
  Future<DeliveryOrder> updateOrderStatus(
    String orderId,
    DeliveryStatus newStatus,
  ) async {
    await _simulateLatency(2);

    final orders = await _getOrSeedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw const AppFailure('Delivery order not found.');
    }

    final current = orders[index];
    if (!current.status.canTransitionTo(newStatus)) {
      throw AppFailure(
        'Invalid status transition from ${current.status.label} to ${newStatus.label}.',
      );
    }

    final now = DateTime.now();
    final updated = current.copyWith(
      status: newStatus,
      estimatedTime: newStatus == DeliveryStatus.delivered
          ? 'Delivered'
          : current.estimatedTime,
      updatedAt: now,
      statusHistory: List<DeliveryHistoryEntry>.unmodifiable([
        ...current.statusHistory,
        DeliveryHistoryEntry(status: newStatus, timestamp: now),
      ]),
    );

    final updatedList = List<DeliveryOrder>.of(orders);
    updatedList[index] = updated;
    await _localDataSource.saveOrders(updatedList);
    return updated;
  }

  @override
  Future<DeliveryOrder> updateOrderNotes(String orderId, String? notes) async {
    await _simulateLatency(3);

    final orders = await _getOrSeedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw const AppFailure('Delivery order not found.');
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
    await _localDataSource.saveOrders(updatedList);
    return updated;
  }

  @override
  Future<void> deleteOrder(String orderId) async {
    await _simulateLatency(2);

    final orders = await _getOrSeedOrders();
    final updatedList = orders.where((order) => order.id != orderId).toList();
    if (updatedList.length == orders.length) {
      throw const AppFailure('Delivery order not found.');
    }

    await _localDataSource.saveOrders(updatedList);
  }

  @override
  Future<List<DeliveryOrder>> resetDemoData() async {
    await _simulateLatency(2);

    final demoOrders = DeliveryDemoSeed.build();
    await _localDataSource.saveOrders(demoOrders);
    return List<DeliveryOrder>.unmodifiable(demoOrders);
  }

  @override
  Future<List<DeliveryOrder>> importOrdersFromJson(String rawJson) async {
    final parsedOrders = DeliveryBackupValidator.parseAndValidate(rawJson);
    await _localDataSource.saveOrders(parsedOrders);
    return parsedOrders;
  }
}
