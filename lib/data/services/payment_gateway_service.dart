import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class PaymentGatewayService {
  final DioClient _dioClient = DioClient();
  
  // Get all payment gateways
  Future<List<PaymentGatewayDto>> getPaymentGateways() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/payment-gateways');
      final List<dynamic> data = response.data;
      return data.map((json) => PaymentGatewayDto.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
  
  // Update gateway configuration
  Future<PaymentGatewayDto> updateGatewayConfig(
    String id,
    UpdateGatewayConfigRequest request,
  ) async {
    try {
      final response = await _dioClient.put(
        '${ApiConfig.apiVersion}/payment-gateways/$id',
        data: request.toJson(),
      );
      return PaymentGatewayDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Toggle gateway enabled status
  Future<PaymentGatewayDto> toggleGateway(String id, bool enabled) async {
    try {
      final response = await _dioClient.patch(
        '${ApiConfig.apiVersion}/payment-gateways/$id/toggle',
        queryParameters: {'enabled': enabled},
      );
      return PaymentGatewayDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}

class PaymentGatewayDto {
  final String id;
  final String name;
  final String type;
  final bool isEnabled;
  final bool isConfigured;
  final Map<String, dynamic>? configuration;
  
  PaymentGatewayDto({
    required this.id,
    required this.name,
    required this.type,
    required this.isEnabled,
    required this.isConfigured,
    this.configuration,
  });
  
  factory PaymentGatewayDto.fromJson(Map<String, dynamic> json) {
    return PaymentGatewayDto(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      isEnabled: json['isEnabled'] ?? false,
      isConfigured: json['isConfigured'] ?? false,
      configuration: json['configuration'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'isEnabled': isEnabled,
      'isConfigured': isConfigured,
      if (configuration != null) 'configuration': configuration,
    };
  }
}

class UpdateGatewayConfigRequest {
  final String apiKey;
  final String apiSecret;
  final Map<String, dynamic>? additionalConfig;
  
  UpdateGatewayConfigRequest({
    required this.apiKey,
    required this.apiSecret,
    this.additionalConfig,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'apiKey': apiKey,
      'apiSecret': apiSecret,
      if (additionalConfig != null) ...additionalConfig!,
    };
  }
}
