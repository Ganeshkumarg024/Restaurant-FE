import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class SubscriptionService {
  final DioClient _dioClient = DioClient();

  // Create subscription
  Future<SubscriptionResponse> createSubscription({
    required String planName,
    required double amount,
  }) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.subscription}/create',
        data: {
          'planName': planName,
          'amount': amount,
        },
      );
      return SubscriptionResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Verify payment
  Future<void> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      await _dioClient.post(
        '${ApiConfig.subscription}/verify',
        data: {
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}

class SubscriptionResponse {
  final String orderId;
  final double amount;
  final String currency;
  final String razorpayKeyId;

  SubscriptionResponse({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.razorpayKeyId,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionResponse(
      orderId: json['orderId'],
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'],
      razorpayKeyId: json['razorpayKeyId'],
    );
  }
}