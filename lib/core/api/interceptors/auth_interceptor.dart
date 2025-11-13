import 'package:dio/dio.dart';
import '../../services/storage_service.dart';
import '../../constants/app_constants.dart';
import '../api_config.dart';
import 'package:uuid/uuid.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Add auth token
    final token = StorageService.getString(AppConstants.keyAuthToken);
    if (token != null) {
      options.headers[ApiConfig.authHeader] = 'Bearer $token';
    }
    
    // Add device ID
    String? deviceId = StorageService.getString(AppConstants.keyDeviceId);
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await StorageService.setString(AppConstants.keyDeviceId, deviceId);
    }
    options.headers[ApiConfig.deviceIdHeader] = deviceId;
    
    handler.next(options);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired, try to refresh
      final refreshToken = StorageService.getString(AppConstants.keyRefreshToken);
      if (refreshToken != null) {
        try {
          // TODO: Implement token refresh logic
          // For now, just pass the error
          handler.next(err);
        } catch (e) {
          handler.next(err);
        }
      } else {
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }
}
