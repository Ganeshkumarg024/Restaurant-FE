import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';
import '../models/order_model.dart';

class OrderService {
  final DioClient _dioClient = DioClient();
  
  // Get all orders
  Future<List<OrderModel>> getAllOrders() async {
    try {
      final response = await _dioClient.get(ApiConfig.orders);
      final List<dynamic> data = response.data;
      return data.map((json) => OrderModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
  
  // Get order by ID
  Future<OrderModel> getOrderById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConfig.orders}/$id');
      return OrderModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Create order
  Future<OrderModel> createOrder(CreateOrderRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiConfig.orders,
        data: request.toJson(),
      );
      return OrderModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Update order status
  Future<OrderModel> updateOrderStatus(String id, String status) async {
    try {
      final response = await _dioClient.patch(
        '${ApiConfig.orders}/$id/status',
        queryParameters: {'status': status},
      );
      return OrderModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}

class CreateOrderRequest {
  final String? tableId;
  final String? customerName;
  final String? customerPhone;
  final String orderType;
  final List<OrderItemRequest> items;
  final String? notes;
  final String? deviceId;
  
  CreateOrderRequest({
    this.tableId,
    this.customerName,
    this.customerPhone,
    required this.orderType,
    required this.items,
    this.notes,
    this.deviceId,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'tableId': tableId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'orderType': orderType,
      'items': items.map((item) => item.toJson()).toList(),
      'notes': notes,
      'deviceId': deviceId,
    };
  }
}

class OrderItemRequest {
  final String menuItemId;
  final int quantity;
  final double unitPrice;
  final String? specialInstructions;

  OrderItemRequest({
    required this.menuItemId,
    required this.quantity,
    required this.unitPrice,
    this.specialInstructions,
  });

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItemId,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'specialInstructions': specialInstructions,
    };
  }
}
