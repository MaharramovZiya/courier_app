import 'package:flutter/foundation.dart';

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

class DeliveryHistoryEntry {
  const DeliveryHistoryEntry({
    required this.status,
    required this.timestamp,
    this.note,
  });

  final DeliveryStatus status;
  final DateTime timestamp;
  final String? note;

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'timestamp': timestamp.toIso8601String(),
      if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
    };
  }

  factory DeliveryHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawNote = (json['note'] as String?)?.trim();
    return DeliveryHistoryEntry(
      status: DeliveryStatus.fromName(json['status'] as String? ?? 'pending'),
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      note: (rawNote == null || rawNote.isEmpty) ? null : rawNote,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeliveryHistoryEntry &&
        other.status == status &&
        other.timestamp == timestamp &&
        other.note == note;
  }

  @override
  int get hashCode => Object.hash(status, timestamp, note);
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
    this.notes,
    this.statusHistory = const [],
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
  final String? notes;
  final List<DeliveryHistoryEntry> statusHistory;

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
    String? notes,
    bool clearNotes = false,
    List<DeliveryHistoryEntry>? statusHistory,
  }) {
    final normalizedNotes = clearNotes
        ? null
        : (notes != null
              ? (notes.trim().isEmpty ? null : notes.trim())
              : this.notes);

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
      notes: normalizedNotes,
      statusHistory: statusHistory ?? this.statusHistory,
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
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      'statusHistory': statusHistory.map((entry) => entry.toJson()).toList(),
    };
  }

  factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final status = DeliveryStatus.fromName(
      json['status'] as String? ?? 'pending',
    );
    final createdAt =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now;
    final updatedAt =
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? createdAt;

    final rawNotes = (json['notes'] as String?)?.trim();
    final notes = (rawNotes == null || rawNotes.isEmpty) ? null : rawNotes;

    final parsedHistory = <DeliveryHistoryEntry>[];
    final rawHistory = json['statusHistory'];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map) {
          parsedHistory.add(
            DeliveryHistoryEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    // Backward compatibility for saved records without statusHistory.
    if (parsedHistory.isEmpty) {
      parsedHistory.add(
        DeliveryHistoryEntry(status: status, timestamp: updatedAt),
      );
    }

    return DeliveryOrder(
      id: json['id'] as String,
      trackingCode: json['trackingCode'] as String,
      recipientName: json['recipientName'] as String,
      address: json['address'] as String,
      status: status,
      estimatedTime: json['estimatedTime'] as String,
      fee: (json['fee'] as num).toDouble(),
      createdAt: createdAt,
      updatedAt: updatedAt,
      notes: notes,
      statusHistory: List<DeliveryHistoryEntry>.unmodifiable(parsedHistory),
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
        other.updatedAt == updatedAt &&
        other.notes == notes &&
        listEquals(other.statusHistory, statusHistory);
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
    notes,
    Object.hashAll(statusHistory),
  );
}
