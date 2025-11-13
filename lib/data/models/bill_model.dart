import 'package:equatable/equatable.dart';
import 'order_item_model.dart';

class BillModel extends Equatable {
  final String id;
  final String billNumber;
  final String orderId;
  final String orderNumber;
  final double subtotal;
  final double taxAmount;
  final double serviceCharge;
  final double discountAmount;
  final double totalAmount;
  final String? paymentMethod;
  final String paymentStatus;
  final DateTime createdAt;
  final List<OrderItemModel> items;
  final String? customerName;

  const BillModel({
    required this.id,
    required this.billNumber,
    required this.orderId,
    required this.orderNumber,
    required this.subtotal,
    required this.taxAmount,
    required this.serviceCharge,
    required this.discountAmount,
    required this.totalAmount,
    this.paymentMethod,
    required this.paymentStatus,
    required this.createdAt,
    required this.items,
    this.customerName,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'] as String,
      billNumber: json['billNumber'] as String,
      orderId: json['orderId'] as String,
      orderNumber: json['orderNumber'] as String,
      subtotal: (json['subtotal'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      serviceCharge: (json['serviceCharge'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String?,
      paymentStatus: json['paymentStatus'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      customerName: json['customerName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'billNumber': billNumber,
      'orderId': orderId,
      'orderNumber': orderNumber,
      'subtotal': subtotal,
      'taxAmount': taxAmount,
      'serviceCharge': serviceCharge,
      'discountAmount': discountAmount,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'customerName': customerName,
    };
  }

  BillModel copyWith({
    String? id,
    String? billNumber,
    String? orderId,
    String? orderNumber,
    double? subtotal,
    double? taxAmount,
    double? serviceCharge,
    double? discountAmount,
    double? totalAmount,
    String? paymentMethod,
    String? paymentStatus,
    DateTime? createdAt,
    List<OrderItemModel>? items,
    String? customerName,
  }) {
    return BillModel(
      id: id ?? this.id,
      billNumber: billNumber ?? this.billNumber,
      orderId: orderId ?? this.orderId,
      orderNumber: orderNumber ?? this.orderNumber,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      discountAmount: discountAmount ?? this.discountAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      customerName: customerName ?? this.customerName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        billNumber,
        orderId,
        orderNumber,
        subtotal,
        taxAmount,
        serviceCharge,
        discountAmount,
        totalAmount,
        paymentMethod,
        paymentStatus,
        createdAt,
        items,
        customerName,
      ];
}