import 'package:dio/dio.dart';
import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class BillingService {
  final DioClient _dioClient = DioClient();
  
  // Generate bill
  Future<BillDto> generateBill(GenerateBillRequest request) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.billing}/generate',
        data: request.toJson(),
      );
      return BillDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Get bill by ID
  Future<BillDto> getBillById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConfig.billing}/$id');
      return BillDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Record payment
  Future<BillDto> recordPayment(String id, PaymentRequest request) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.billing}/$id/payment',
        data: request.toJson(),
      );
      return BillDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Download invoice
  Future<List<int>> downloadInvoice(String id) async {
    try {
      final response = await _dioClient.get(
        '${ApiConfig.billing}/$id/download',
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}

class BillDto {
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
  
  BillDto({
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
  });
  
  factory BillDto.fromJson(Map<String, dynamic> json) {
    return BillDto(
      id: json['id'],
      billNumber: json['billNumber'],
      orderId: json['orderId'],
      orderNumber: json['orderNumber'],
      subtotal: (json['subtotal'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      serviceCharge: (json['serviceCharge'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'],
      paymentStatus: json['paymentStatus'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class GenerateBillRequest {
  final String orderId;
  final String paymentMethod;
  final double discountAmount;
  
  GenerateBillRequest({
    required this.orderId,
    required this.paymentMethod,
    this.discountAmount = 0.0,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'paymentMethod': paymentMethod,
      'discountAmount': discountAmount,
    };
  }
}

class PaymentRequest {
  final double amount;
  final String paymentMethod;
  
  PaymentRequest({
    required this.amount,
    required this.paymentMethod,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'paymentMethod': paymentMethod,
    };
  }
}
