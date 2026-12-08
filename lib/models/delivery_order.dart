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

  bool canTransitionTo(DeliveryStatus target) => nextStatus == target;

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

  static DeliveryStatus fromName(String value) {
    return DeliveryStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => DeliveryStatus.pending,
    );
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
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String trackingCode;
  final String recipientName;
  final String address;
  final DeliveryStatus status;
  final String estimatedTime;
  final double fee;
  final DateTime createdAt;
  final DateTime updatedAt;

  DeliveryOrder copyWith({
    String? id,
    String? trackingCode,
    String? recipientName,
    String? address,
    DeliveryStatus? status,
    String? estimatedTime,
    double? fee,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DeliveryOrder(
      id: id ?? this.id,
      trackingCode: trackingCode ?? this.trackingCode,
      recipientName: recipientName ?? this.recipientName,
      address: address ?? this.address,
      status: status ?? this.status,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      fee: fee ?? this.fee,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trackingCode': trackingCode,
      'recipientName': recipientName,
      'address': address,
      'status': status.name,
      'estimatedTime': estimatedTime,
      'fee': fee,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final createdAt =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now;
    final updatedAt =
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? createdAt;

    return DeliveryOrder(
      id: json['id'] as String,
      trackingCode: json['trackingCode'] as String,
      recipientName: json['recipientName'] as String,
      address: json['address'] as String,
      status: DeliveryStatus.fromName(json['status'] as String? ?? 'pending'),
      estimatedTime: json['estimatedTime'] as String,
      fee: (json['fee'] as num).toDouble(),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeliveryOrder &&
        other.id == id &&
        other.trackingCode == trackingCode &&
        other.recipientName == recipientName &&
        other.address == address &&
        other.status == status &&
        other.estimatedTime == estimatedTime &&
        other.fee == fee &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    trackingCode,
    recipientName,
    address,
    status,
    estimatedTime,
    fee,
    createdAt,
    updatedAt,
  );
}
