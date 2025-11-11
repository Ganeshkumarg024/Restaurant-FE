import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/order_model.dart';
import '../../data/models/order_item_model.dart';
import '../../data/models/menu_item_model.dart';
import '../../core/constants/app_constants.dart';

class OrderProvider with ChangeNotifier {
  final List<OrderModel> _orders = [];
  final List<OrderItemModel> _currentOrderItems = [];
  String _currentOrderType = AppConstants.orderDineIn;
  String? _currentTableNumber;
  double _discount = 0.0;
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  List<OrderItemModel> get currentOrderItems => _currentOrderItems;
  String get currentOrderType => _currentOrderType;
  String? get currentTableNumber => _currentTableNumber;
  double get discount => _discount;
  bool get isLoading => _isLoading;

  int get activeOrdersCount => _orders.where((o) => o.status != AppConstants.statusCompleted).length;
  int get pendingPaymentsCount => _orders.where((o) => o.status == AppConstants.statusReady).length;

  double get subtotal {
    return _currentOrderItems.fold(0.0, (sum, item) => sum + item.total);
  }

  double get taxAmount {
    return subtotal * AppConstants.gst;
  }

  double get total {
    return subtotal + taxAmount - _discount;
  }

  void setOrderType(String type) {
    _currentOrderType = type;
    notifyListeners();
  }

  void setTableNumber(String? tableNumber) {
    _currentTableNumber = tableNumber;
    notifyListeners();
  }

  void addItem(MenuItemModel menuItem) {
    final existingIndex = _currentOrderItems.indexWhere(
      (item) => item.menuItem.id == menuItem.id,
    );

    if (existingIndex >= 0) {
      _currentOrderItems[existingIndex] = _currentOrderItems[existingIndex].copyWith(
        quantity: _currentOrderItems[existingIndex].quantity + 1,
      );
    } else {
      _currentOrderItems.add(OrderItemModel(
        menuItem: menuItem,
        quantity: 1,
        price: menuItem.price,
      ));
    }
    notifyListeners();
  }

  void removeItem(String menuItemId) {
    _currentOrderItems.removeWhere((item) => item.menuItem.id == menuItemId);
    notifyListeners();
  }

  void updateItemQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }

    final index = _currentOrderItems.indexWhere(
      (item) => item.menuItem.id == menuItemId,
    );

    if (index >= 0) {
      _currentOrderItems[index] = _currentOrderItems[index].copyWith(
        quantity: quantity,
      );
      notifyListeners();
    }
  }

  void setDiscount(double amount) {
    _discount = amount;
    notifyListeners();
  }

  Future<OrderModel> createOrder(String paymentMethod) async {
    _isLoading = true;
    notifyListeners();

    try {
      final order = OrderModel(
        id: const Uuid().v4(),
        orderNumber: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
        orderType: _currentOrderType,
        tableNumber: _currentTableNumber,
        items: List.from(_currentOrderItems),
        subtotal: subtotal,
        tax: taxAmount,
        discount: _discount,
        total: total,
        status: AppConstants.statusPending,
        paymentMethod: paymentMethod,
        createdAt: DateTime.now(),
      );

      _orders.insert(0, order);
      
      // Clear current order
      _currentOrderItems.clear();
      _discount = 0.0;
      _currentTableNumber = null;

      _isLoading = false;
      notifyListeners();
      
      return order;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void clearCurrentOrder() {
    _currentOrderItems.clear();
    _discount = 0.0;
    _currentTableNumber = null;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    // Load orders from storage or API
    // For now, using mock data
    notifyListeners();
  }
}
