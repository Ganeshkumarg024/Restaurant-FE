import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/order_model.dart';
import '../../data/models/order_item_model.dart';
import '../../data/models/menu_item_model.dart';
import '../../data/services/order_service.dart';
import '../../core/services/database_service.dart';
import '../../core/services/sync_manager.dart';
import '../../core/constants/app_constants.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();
  final DatabaseService _databaseService = DatabaseService();
  final SyncManager _syncManager = SyncManager();

  final List<OrderModel> _orders = [];
  final List<OrderItemModel> _currentOrderItems = [];
  String _currentOrderType = AppConstants.orderDineIn;
  String? _currentTableId;
  String? _currentTableName;
  String? _customerName;
  String? _customerPhone;
  String? _notes;
  double _discount = 0.0;
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  List<OrderItemModel> get currentOrderItems => _currentOrderItems;
  String get currentOrderType => _currentOrderType;
  String? get currentTableId => _currentTableId;
  String? get currentTableName => _currentTableName;
  String? get customerName => _customerName;
  String? get customerPhone => _customerPhone;
  String? get notes => _notes;
  double get discount => _discount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get activeOrdersCount {
    final count = _orders.where((o) => o.orderStatus != 'COMPLETED').length;
    debugPrint('OrderProvider: activeOrdersCount = $count (total orders: ${_orders.length})');
    return count;
  }

  int get pendingPaymentsCount {
    final count = _orders.where((o) => o.orderStatus == 'READY').length;
    debugPrint('OrderProvider: pendingPaymentsCount = $count');
    return count;
  }

  double get subtotal {
    return _currentOrderItems.fold(0.0, (sum, item) => sum + item.total);
  }

  double get taxAmount {
    return subtotal * AppConstants.gst;
  }

  double get serviceCharge {
    return subtotal * 0.05; // 5% service charge
  }

  double get total {
    return subtotal + taxAmount + serviceCharge - _discount;
  }

  void setOrderType(String type) {
    _currentOrderType = type;
    notifyListeners();
  }

  void setTable(String? tableId, String? tableName) {
    _currentTableId = tableId;
    _currentTableName = tableName;
    notifyListeners();
  }

  void setTableNumber(String? tableNumber) {
    _currentTableName = tableNumber;
    notifyListeners();
  }

  void setCustomerInfo({String? name, String? phone}) {
    _customerName = name;
    _customerPhone = phone;
    notifyListeners();
  }

  void setNotes(String? notes) {
    _notes = notes;
    notifyListeners();
  }

  void addItem(MenuItemModel menuItem, {String? specialInstructions}) {
    final existingIndex = _currentOrderItems.indexWhere(
      (item) => item.menuItemId == menuItem.id && item.specialInstructions == specialInstructions,
    );

    if (existingIndex >= 0) {
      final existingItem = _currentOrderItems[existingIndex];
      _currentOrderItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
    } else {
      _currentOrderItems.add(OrderItemModel(
        id: const Uuid().v4(),
        menuItemId: menuItem.id,
        itemName: menuItem.name,
        quantity: 1,
        unitPrice: menuItem.price,
        totalPrice: menuItem.price,
        specialInstructions: specialInstructions,
      ));
    }
    notifyListeners();
  }

  void removeItem(String itemId) {
    _currentOrderItems.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void updateItemQuantity(String itemId, int quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }

    final index = _currentOrderItems.indexWhere((item) => item.id == itemId);

    if (index >= 0) {
      final item = _currentOrderItems[index];
      _currentOrderItems[index] = item.copyWith(
        quantity: quantity,
        totalPrice: item.unitPrice * quantity,
      );
      notifyListeners();
    }
  }

  void updateItemSpecialInstructions(String itemId, String? instructions) {
    final index = _currentOrderItems.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      _currentOrderItems[index] = _currentOrderItems[index].copyWith(
        specialInstructions: instructions,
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
    _errorMessage = null;
    notifyListeners();

    try {
      final request = CreateOrderRequest(
        tableId: _currentTableId,
        customerName: _customerName,
        customerPhone: _customerPhone,
        orderType: _currentOrderType,
        items: _currentOrderItems.map((item) => OrderItemRequest(
          menuItemId: item.menuItemId,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          specialInstructions: item.specialInstructions,
        )).toList(),
        notes: _notes,
      );

      // Create order via API
      final order = await _orderService.createOrder(request);

      // Save to local database
      await _databaseService.insertOrder(order);

      // Add to in-memory list
      _orders.insert(0, order);

      // Queue for sync
      await _syncManager.queueForSync('order', order.id, 'create', order.toJson());

      // Clear current order
      clearCurrentOrder();

      _isLoading = false;
      notifyListeners();

      return order;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      final updatedOrder = await _orderService.updateOrderStatus(orderId, status);

      // Update local database
      await _databaseService.insertOrder(updatedOrder);

      // Update in-memory list
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        _orders[index] = updatedOrder;
      }

      // Queue for sync
      await _syncManager.queueForSync('order', orderId, 'update', {'status': status});

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void clearCurrentOrder() {
    _currentOrderItems.clear();
    _discount = 0.0;
    _currentTableId = null;
    _currentTableName = null;
    _customerName = null;
    _customerPhone = null;
    _notes = null;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Try to load from local database first
      _orders.clear();
      _orders.addAll(await _databaseService.getOrders());

      // If we have internet, sync with backend
      if (await _syncManager.isOnline()) {
        await _syncOrdersFromBackend();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load orders: ${e.toString()}';
      debugPrint('OrderProvider: Failed to load orders: $e');
      // Load mock data for development
      _loadMockOrdersData();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncOrdersFromBackend() async {
    try {
      final backendOrders = await _orderService.getAllOrders();

      // Update local database
      for (var order in backendOrders) {
        await _databaseService.insertOrder(order);
      }

      // Update in-memory list
      _orders.clear();
      _orders.addAll(backendOrders);
    } catch (e) {
      // If backend fails, use local data
      debugPrint('Failed to sync orders from backend: $e');
    }
  }

  OrderModel? getOrderById(String id) {
    try {
      return _orders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  void _loadMockOrdersData() {
    final mockOrders = [
      OrderModel(
        id: '1',
        orderNumber: 'ORD-001',
        tableId: 'T1',
        tableName: 'Table 1',
        customerName: 'John Doe',
        customerPhone: '9876543210',
        orderStatus: 'COMPLETED',
        orderType: 'dine_in',
        subtotal: 470.0,
        taxAmount: 47.0,
        serviceCharge: 23.5,
        totalAmount: 540.5,
        items: [
          OrderItemModel(
            id: '1',
            menuItemId: '3',
            itemName: 'Paneer Butter Masala',
            quantity: 1,
            unitPrice: 220.0,
            totalPrice: 220.0,
          ),
          OrderItemModel(
            id: '2',
            menuItemId: '4',
            itemName: 'Chicken Biryani',
            quantity: 1,
            unitPrice: 250.0,
            totalPrice: 250.0,
          ),
        ],
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      OrderModel(
        id: '2',
        orderNumber: 'ORD-002',
        tableId: null,
        tableName: null,
        customerName: 'Jane Smith',
        customerPhone: '9876543211',
        orderStatus: 'PREPARING',
        orderType: 'takeaway',
        subtotal: 160.0,
        taxAmount: 16.0,
        serviceCharge: 8.0,
        totalAmount: 184.0,
        items: [
          OrderItemModel(
            id: '3',
            menuItemId: '1',
            itemName: 'Spring Rolls',
            quantity: 1,
            unitPrice: 120.0,
            totalPrice: 120.0,
          ),
          OrderItemModel(
            id: '4',
            menuItemId: '6',
            itemName: 'Masala Chai',
            quantity: 1,
            unitPrice: 40.0,
            totalPrice: 40.0,
          ),
        ],
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];

    _orders.clear();
    _orders.addAll(mockOrders);

    debugPrint('OrderProvider: Mock orders data loaded');
  }
}
