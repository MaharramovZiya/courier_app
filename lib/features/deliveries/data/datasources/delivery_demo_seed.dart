import '../../domain/entities/delivery_order.dart';

/// Deterministic seed factory for initial demo delivery orders.
abstract final class DeliveryDemoSeed {
  static List<DeliveryOrder> build() {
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
}
