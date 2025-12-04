import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class NotificationService {
  final DioClient _dioClient = DioClient();
  
  // Get notification preferences
  Future<NotificationPreferencesDto> getNotificationPreferences() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/notifications/preferences');
      return NotificationPreferencesDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Update notification preferences
  Future<NotificationPreferencesDto> updateNotificationPreferences(
    UpdateNotificationPreferencesRequest request,
  ) async {
    try {
      final response = await _dioClient.put(
        '${ApiConfig.apiVersion}/notifications/preferences',
        data: request.toJson(),
      );
      return NotificationPreferencesDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}

class NotificationPreferencesDto {
  final bool orderNotifications;
  final bool paymentNotifications;
  final bool inventoryAlerts;
  final bool dailyReports;
  final bool emailNotifications;
  final bool pushNotifications;
  final bool smsNotifications;
  
  NotificationPreferencesDto({
    required this.orderNotifications,
    required this.paymentNotifications,
    required this.inventoryAlerts,
    required this.dailyReports,
    required this.emailNotifications,
    required this.pushNotifications,
    required this.smsNotifications,
  });
  
  factory NotificationPreferencesDto.fromJson(Map<String, dynamic> json) {
    return NotificationPreferencesDto(
      orderNotifications: json['orderNotifications'] ?? true,
      paymentNotifications: json['paymentNotifications'] ?? true,
      inventoryAlerts: json['inventoryAlerts'] ?? false,
      dailyReports: json['dailyReports'] ?? true,
      emailNotifications: json['emailNotifications'] ?? true,
      pushNotifications: json['pushNotifications'] ?? true,
      smsNotifications: json['smsNotifications'] ?? false,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'orderNotifications': orderNotifications,
      'paymentNotifications': paymentNotifications,
      'inventoryAlerts': inventoryAlerts,
      'dailyReports': dailyReports,
      'emailNotifications': emailNotifications,
      'pushNotifications': pushNotifications,
      'smsNotifications': smsNotifications,
    };
  }
}

class UpdateNotificationPreferencesRequest {
  final bool orderNotifications;
  final bool paymentNotifications;
  final bool inventoryAlerts;
  final bool dailyReports;
  final bool emailNotifications;
  final bool pushNotifications;
  final bool smsNotifications;
  
  UpdateNotificationPreferencesRequest({
    required this.orderNotifications,
    required this.paymentNotifications,
    required this.inventoryAlerts,
    required this.dailyReports,
    required this.emailNotifications,
    required this.pushNotifications,
    required this.smsNotifications,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'orderNotifications': orderNotifications,
      'paymentNotifications': paymentNotifications,
      'inventoryAlerts': inventoryAlerts,
      'dailyReports': dailyReports,
      'emailNotifications': emailNotifications,
      'pushNotifications': pushNotifications,
      'smsNotifications': smsNotifications,
    };
  }
}
