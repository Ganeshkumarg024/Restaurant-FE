import 'package:equatable/equatable.dart';
import 'order_item_model.dart';

class OrderModel extends Equatable {
  final String id;
  final String orderNumber;
  final String? tableId;
  final String? tableName;
  final String? customerName;
  final String? customerPhone;
  final String orderStatus;
  final String orderType;
  final double subtotal;
  final double taxAmount;
  final double serviceCharge;
  final double totalAmount;
  final List<OrderItemModel> items;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    this.tableId,
    this.tableName,
    this.customerName,
    this.customerPhone,
    required this.orderStatus,
    required this.orderType,
    required this.subtotal,
    required this.taxAmount,
    required this.serviceCharge,
    required this.totalAmount,
    required this.items,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List)
        .map((item) => OrderItemModel.fromJson(item))
        .toList();

    // Calculate totals from items if not provided by API
    final subtotal = json['subtotal'] != null
        ? (json['subtotal'] as num).toDouble()
        : items.fold(0.0, (sum, item) => sum + item.totalPrice);

    final taxAmount = json['taxAmount'] != null
        ? (json['taxAmount'] as num).toDouble()
        : 0.0; // Could calculate GST if needed

    final serviceCharge = json['serviceCharge'] != null
        ? (json['serviceCharge'] as num).toDouble()
        : 0.0; // Could calculate service charge if needed

    final totalAmount = json['totalAmount'] != null
        ? (json['totalAmount'] as num).toDouble()
        : subtotal + taxAmount + serviceCharge;

    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String,
      tableId: json['tableId'] as String?,
      tableName: json['tableName'] as String?,
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      orderStatus: json['orderStatus'] as String,
      orderType: json['orderType'] as String,
      subtotal: subtotal,
      taxAmount: taxAmount,
      serviceCharge: serviceCharge,
      totalAmount: totalAmount,
      items: items,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'tableId': tableId,
      'tableName': tableName,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'orderStatus': orderStatus,
      'orderType': orderType,
      'subtotal': subtotal,
      'taxAmount': taxAmount,
      'serviceCharge': serviceCharge,
      'totalAmount': totalAmount,
      'items': items.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? tableId,
    String? tableName,
    String? customerName,
    String? customerPhone,
    String? orderStatus,
    String? orderType,
    double? subtotal,
    double? taxAmount,
    double? serviceCharge,
    double? totalAmount,
    List<OrderItemModel>? items,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      tableId: tableId ?? this.tableId,
      tableName: tableName ?? this.tableName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      orderStatus: orderStatus ?? this.orderStatus,
      orderType: orderType ?? this.orderType,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      totalAmount: totalAmount ?? this.totalAmount,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        tableId,
        tableName,
        customerName,
        customerPhone,
        orderStatus,
        orderType,
        subtotal,
        taxAmount,
        serviceCharge,
        totalAmount,
        items,
        createdAt,
      ];
}
