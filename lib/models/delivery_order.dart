enum DeliveryStatus {
  pending,
  pickedUp,
  onTheWay,
  delivered;

  String get label {
    switch (this) {
      case DeliveryStatus.pending:
        return 'Pending';
      case DeliveryStatus.pickedUp:
        return 'Picked Up';
      case DeliveryStatus.onTheWay:
        return 'On the Way';
      case DeliveryStatus.delivered:
        return 'Delivered';
    }
  }

  bool get isActive => this != DeliveryStatus.delivered;

  int get stepIndex => index;

  DeliveryStatus? get nextStatus {
    switch (this) {
      case DeliveryStatus.pending:
        return DeliveryStatus.pickedUp;
      case DeliveryStatus.pickedUp:
        return DeliveryStatus.onTheWay;
      case DeliveryStatus.onTheWay:
        return DeliveryStatus.delivered;
      case DeliveryStatus.delivered:
        return null;
    }
  }

  String? get nextActionLabel {
    switch (this) {
      case DeliveryStatus.pending:
        return 'Mark as Picked Up';
      case DeliveryStatus.pickedUp:
        return 'Start Delivery (On the Way)';
      case DeliveryStatus.onTheWay:
        return 'Mark as Delivered';
      case DeliveryStatus.delivered:
        return null;
    }
  }
}

class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.trackingCode,
    required this.recipientName,
    required this.address,
    required this.status,
    required this.estimatedTime,
    required this.fee,
  });

  final String id;
  final String trackingCode;
  final String recipientName;
  final String address;
  final DeliveryStatus status;
  final String estimatedTime;
  final double fee;

  DeliveryOrder copyWith({
    String? id,
    String? trackingCode,
    String? recipientName,
    String? address,
    DeliveryStatus? status,
    String? estimatedTime,
    double? fee,
  }) {
    return DeliveryOrder(
      id: id ?? this.id,
      trackingCode: trackingCode ?? this.trackingCode,
      recipientName: recipientName ?? this.recipientName,
      address: address ?? this.address,
      status: status ?? this.status,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      fee: fee ?? this.fee,
    );
  }
}
