import 'package:flutter/foundation.dart';

import '../models/delivery_order.dart';
import '../services/courier_service.dart';

enum DeliveryFilter {
  all,
  active,
  delivered;

  String get label {
    switch (this) {
      case DeliveryFilter.all:
        return 'All';
      case DeliveryFilter.active:
        return 'Active';
      case DeliveryFilter.delivered:
        return 'Delivered';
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
  String get searchQuery => _searchQuery;
  bool get isUpdating => _isUpdating;

  int get totalCount => _orders.length;

  int get activeCount => _orders.where((order) => order.status.isActive).length;

  int get deliveredCount =>
      _orders.where((order) => order.status == DeliveryStatus.delivered).length;

  bool get hasActiveFilters =>
      _selectedFilter != DeliveryFilter.all || _searchQuery.trim().isNotEmpty;

  List<DeliveryOrder> get filteredOrders {
    final query = _searchQuery.trim().toLowerCase();

    return _orders
        .where((order) {
          final matchesFilter = switch (_selectedFilter) {
            DeliveryFilter.all => true,
            DeliveryFilter.active => order.status.isActive,
            DeliveryFilter.delivered =>
              order.status == DeliveryStatus.delivered,
          };

          if (!matchesFilter) return false;

          if (query.isEmpty) return true;

          return order.trackingCode.toLowerCase().contains(query) ||
              order.recipientName.toLowerCase().contains(query);
        })
        .toList(growable: false);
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
}
