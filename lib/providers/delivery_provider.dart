import 'package:flutter/foundation.dart';

import '../models/delivery_order.dart';
import '../models/delivery_summary.dart';
import '../services/courier_service.dart';

enum DeliveryFilter {
  all,
  active,
  delivered,
  highFee;

  static const double highFeeThreshold = 5.0;

  String get label {
    switch (this) {
      case DeliveryFilter.all:
        return 'All';
      case DeliveryFilter.active:
        return 'Active';
      case DeliveryFilter.delivered:
        return 'Delivered';
      case DeliveryFilter.highFee:
        return 'High Fee (\$5+)';
    }
  }
}

enum DeliverySortOption {
  newestFirst,
  highestFee,
  statusPriority;

  String get label {
    switch (this) {
      case DeliverySortOption.newestFirst:
        return 'Newest First';
      case DeliverySortOption.highestFee:
        return 'Highest Fee';
      case DeliverySortOption.statusPriority:
        return 'Status Priority';
    }
  }
}

enum DeliveryViewState { initial, loading, loaded, error }

class DeliveryProvider extends ChangeNotifier {
  DeliveryProvider({CourierService? service})
    : _service = service ?? CourierService();

  final CourierService _service;

  List<DeliveryOrder> _orders = const [];
  DeliveryViewState _viewState = DeliveryViewState.initial;
  String? _errorMessage;
  DeliveryFilter _selectedFilter = DeliveryFilter.all;
  DeliverySortOption _sortOption = DeliverySortOption.newestFirst;
  String _searchQuery = '';
  bool _isUpdating = false;
  bool _disposed = false;

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  DeliveryViewState get viewState => _viewState;
  String? get errorMessage => _errorMessage;
  DeliveryFilter get selectedFilter => _selectedFilter;
  DeliverySortOption get sortOption => _sortOption;
  String get searchQuery => _searchQuery;
  bool get isUpdating => _isUpdating;

  int get totalCount => _orders.length;

  int get activeCount => _orders.where((order) => order.status.isActive).length;

  int get deliveredCount =>
      _orders.where((order) => order.status == DeliveryStatus.delivered).length;

  DeliverySummary get summary => DeliverySummary.fromOrders(_orders);

  bool get hasActiveFilters =>
      _selectedFilter != DeliveryFilter.all || _searchQuery.trim().isNotEmpty;

  List<DeliveryOrder> get filteredOrders {
    final query = _searchQuery.trim().toLowerCase();

    final matches = _orders.where((order) {
      final matchesFilter = switch (_selectedFilter) {
        DeliveryFilter.all => true,
        DeliveryFilter.active => order.status.isActive,
        DeliveryFilter.delivered => order.status == DeliveryStatus.delivered,
        DeliveryFilter.highFee => order.fee >= DeliveryFilter.highFeeThreshold,
      };

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      return order.trackingCode.toLowerCase().contains(query) ||
          order.recipientName.toLowerCase().contains(query);
    }).toList();

    matches.sort((a, b) {
      switch (_sortOption) {
        case DeliverySortOption.newestFirst:
          return b.createdAt.compareTo(a.createdAt);
        case DeliverySortOption.highestFee:
          final feeCompare = b.fee.compareTo(a.fee);
          return feeCompare != 0
              ? feeCompare
              : b.createdAt.compareTo(a.createdAt);
        case DeliverySortOption.statusPriority:
          final statusCompare = a.status.stepIndex.compareTo(
            b.status.stepIndex,
          );
          return statusCompare != 0
              ? statusCompare
              : b.createdAt.compareTo(a.createdAt);
      }
    });

    return List<DeliveryOrder>.unmodifiable(matches);
  }

  DeliveryOrder? getOrderById(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<void> loadOrders({bool forceError = false}) async {
    _viewState = DeliveryViewState.loading;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      _orders = await _service.fetchOrders(forceError: forceError);
      _viewState = DeliveryViewState.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _viewState = DeliveryViewState.error;
    }

    _safeNotifyListeners();
  }

  Future<void> refreshOrders() async {
    try {
      _orders = await _service.fetchOrders();
      _errorMessage = null;
      _viewState = DeliveryViewState.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _viewState = DeliveryViewState.error;
    }
    _safeNotifyListeners();
  }

  void setFilter(DeliveryFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    _safeNotifyListeners();
  }

  void setSortOption(DeliverySortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    _safeNotifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _safeNotifyListeners();
  }

  void clearFilters() {
    _selectedFilter = DeliveryFilter.all;
    _searchQuery = '';
    _safeNotifyListeners();
  }

  Future<DeliveryOrder?> addOrder({
    required String recipientName,
    required String address,
    required String estimatedTime,
    required double fee,
    String? notes,
  }) async {
    if (_isUpdating) return null;

    _isUpdating = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final created = await _service.createOrder(
        recipientName: recipientName,
        address: address,
        estimatedTime: estimatedTime,
        fee: fee,
        notes: notes,
      );
      _orders = [created, ..._orders];
      if (_selectedFilter == DeliveryFilter.delivered) {
        _selectedFilter = DeliveryFilter.all;
      }
      _viewState = DeliveryViewState.loaded;
      return created;
    } catch (error) {
      _errorMessage = error.toString();
      return null;
    } finally {
      _isUpdating = false;
      _safeNotifyListeners();
    }
  }

  Future<DeliveryOrder?> duplicateOrder(String orderId) async {
    final source = getOrderById(orderId);
    if (source == null || _isUpdating) return null;

    return addOrder(
      recipientName: source.recipientName,
      address: source.address,
      estimatedTime: source.status == DeliveryStatus.delivered
          ? '30 mins'
          : source.estimatedTime,
      fee: source.fee,
      notes: source.notes,
    );
  }

  Future<bool> advanceOrderStatus(String orderId) async {
    final order = getOrderById(orderId);
    final nextStatus = order?.status.nextStatus;
    if (order == null || nextStatus == null || _isUpdating) {
      return false;
    }

    _isUpdating = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final updatedOrder = await _service.updateOrderStatus(
        orderId,
        nextStatus,
      );
      _orders = _orders
          .map((item) => item.id == orderId ? updatedOrder : item)
          .toList(growable: false);
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isUpdating = false;
      _safeNotifyListeners();
    }
  }

  Future<bool> updateOrderNotes(String orderId, String? notes) async {
    if (_isUpdating) return false;

    _isUpdating = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final updatedOrder = await _service.updateOrderNotes(orderId, notes);
      _orders = _orders
          .map((item) => item.id == orderId ? updatedOrder : item)
          .toList(growable: false);
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isUpdating = false;
      _safeNotifyListeners();
    }
  }

  Future<bool> deleteOrder(String orderId) async {
    if (_isUpdating) return false;

    _isUpdating = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      await _service.deleteOrder(orderId);
      _orders = _orders
          .where((order) => order.id != orderId)
          .toList(growable: false);
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isUpdating = false;
      _safeNotifyListeners();
    }
  }

  Future<bool> resetDemoData() async {
    if (_isUpdating) return false;

    _isUpdating = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      _orders = await _service.resetDemoData();
      _selectedFilter = DeliveryFilter.all;
      _sortOption = DeliverySortOption.newestFirst;
      _searchQuery = '';
      _viewState = DeliveryViewState.loaded;
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isUpdating = false;
      _safeNotifyListeners();
    }
  }

  String exportBackupJson() => summary.toJsonString();

  Future<int?> importBackupJson(String rawJson) async {
    if (_isUpdating) return null;

    _isUpdating = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final restored = await _service.importOrdersFromJson(rawJson);
      _orders = restored;
      _selectedFilter = DeliveryFilter.all;
      _searchQuery = '';
      _viewState = DeliveryViewState.loaded;
      return restored.length;
    } catch (error) {
      _errorMessage = error.toString();
      return null;
    } finally {
      _isUpdating = false;
      _safeNotifyListeners();
    }
  }
}
