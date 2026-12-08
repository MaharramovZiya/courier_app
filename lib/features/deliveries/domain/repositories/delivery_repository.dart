import '../entities/delivery_order.dart';

/// Domain contract decoupling presentation state holders from storage details.
abstract interface class DeliveryRepository {
  Future<List<DeliveryOrder>> fetchOrders({bool forceError = false});

  Future<DeliveryOrder> createOrder({
    required String recipientName,
    required String address,
    required String estimatedTime,
    required double fee,
    String? notes,
  });

  Future<DeliveryOrder> updateOrderStatus(
    String orderId,
    DeliveryStatus newStatus,
  );

  Future<DeliveryOrder> updateOrderNotes(String orderId, String? notes);

  Future<void> deleteOrder(String orderId);

  Future<List<DeliveryOrder>> resetDemoData();

  Future<List<DeliveryOrder>> importOrdersFromJson(String rawJson);
}
