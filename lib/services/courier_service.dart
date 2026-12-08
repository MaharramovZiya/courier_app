import 'dart:async';

import '../models/delivery_order.dart';

class CourierServiceException implements Exception {
  const CourierServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CourierService {
  CourierService({
    this.networkDelay = const Duration(milliseconds: 600),
  });

  final Duration networkDelay;

  final List<DeliveryOrder> _mockOrders = [
    const DeliveryOrder(
      id: 'ord-101',
      trackingCode: 'CR-2026-001',
      recipientName: 'Aysel Mammadova',
      address: '28 May St, Building 14, Apt 5, Baku',
      status: DeliveryStatus.onTheWay,
      estimatedTime: '15 mins',
      fee: 4.50,
    ),
    const DeliveryOrder(
      id: 'ord-102',
      trackingCode: 'CR-2026-002',
      recipientName: 'Elvin Aliyev',
      address: 'Nizami St 92, Office 304, Baku',
      status: DeliveryStatus.pending,
      estimatedTime: '40 mins',
      fee: 6.00,
    ),
    const DeliveryOrder(
      id: 'ord-103',
      trackingCode: 'CR-2026-003',
      recipientName: 'Nigar Hasanova',
      address: 'Heydar Aliyev Ave 105, Block B, Baku',
      status: DeliveryStatus.pickedUp,
      estimatedTime: '25 mins',
      fee: 5.20,
    ),
    const DeliveryOrder(
      id: 'ord-104',
      trackingCode: 'CR-2026-004',
      recipientName: 'Rashad Guliyev',
      address: 'Tbilisi Ave 49, Entrance 2, Baku',
      status: DeliveryStatus.delivered,
      estimatedTime: 'Delivered at 14:20',
      fee: 3.80,
    ),
    const DeliveryOrder(
      id: 'ord-105',
      trackingCode: 'CR-2026-005',
      recipientName: 'Leyla Karimova',
      address: 'Khatai District, Babek Ave 21, Baku',
      status: DeliveryStatus.pending,
      estimatedTime: '50 mins',
      fee: 7.50,
    ),
    const DeliveryOrder(
      id: 'ord-106',
      trackingCode: 'CR-2026-006',
      recipientName: 'Tural Ismayilov',
      address: 'Yasamal District, Sharifzadeh St 118, Baku',
      status: DeliveryStatus.delivered,
      estimatedTime: 'Delivered at 11:45',
      fee: 4.00,
    ),
  ];

  Future<List<DeliveryOrder>> fetchOrders({bool forceError = false}) async {
    await Future<void>.delayed(networkDelay);

    if (forceError) {
      throw const CourierServiceException(
        'Unable to reach courier dispatch server. Please try again.',
      );
    }

    return List<DeliveryOrder>.unmodifiable(_mockOrders);
  }

  Future<DeliveryOrder> updateOrderStatus(
    String orderId,
    DeliveryStatus newStatus,
  ) async {
    await Future<void>.delayed(
      Duration(milliseconds: networkDelay.inMilliseconds ~/ 2),
    );

    final index = _mockOrders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw const CourierServiceException('Delivery order not found.');
    }

    final current = _mockOrders[index];
    final updated = current.copyWith(
      status: newStatus,
      estimatedTime: newStatus == DeliveryStatus.delivered
          ? 'Delivered just now'
          : current.estimatedTime,
    );

    _mockOrders[index] = updated;
    return updated;
  }
}
