import 'package:equatable/equatable.dart';
import 'order_item_model.dart';

class OrderModel extends Equatable {
  final String id;
  final String orderNumber;
  final String orderType;
  final String? tableNumber;
  final List<OrderItemModel> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final String status;
  final String paymentMethod;
  final DateTime createdAt;
  final DateTime? completedAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    this.tableNumber,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    this.completedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String,
      orderType: json['orderType'] as String,
      tableNumber: json['tableNumber'] as String?,
      items: (json['items'] as List)
          .map((item) => OrderItemModel.fromJson(item))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      status: json['status'] as String,
      paymentMethod: json['paymentMethod'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'orderType': orderType,
      'tableNumber': tableNumber,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'total': total,
      'status': status,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? orderType,
    String? tableNumber,
    List<OrderItemModel>? items,
    double? subtotal,
    double? tax,
    double? discount,
    double? total,
    String? status,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      orderType: orderType ?? this.orderType,
      tableNumber: tableNumber ?? this.tableNumber,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        orderType,
        tableNumber,
        items,
        subtotal,
        tax,
        discount,
        total,
        status,
        paymentMethod,
        createdAt,
        completedAt,
      ];
}
