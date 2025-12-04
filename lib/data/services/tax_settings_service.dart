import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';
import '../../core/services/storage_service.dart';
import '../../core/constants/app_constants.dart';

class TaxSettingsService {
  final DioClient _dioClient = DioClient();
  
  // Get tax settings
  Future<TaxSettingsDto> getTaxSettings() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/settings/tax');
      return TaxSettingsDto.fromJson(response.data);
    } catch (e) {
      // Fallback to local storage if API fails
      final localSettings = await StorageService.getObject(AppConstants.keyTaxSettings);
      if (localSettings != null) {
        return TaxSettingsDto.fromJson(localSettings);
      }
      // Default settings
      return TaxSettingsDto(
        enabled: true,
        percentage: 10.0,
        label: 'Tax',
      );
    }
  }
  
  // Update tax settings
  Future<TaxSettingsDto> updateTaxSettings(UpdateTaxSettingsRequest request) async {
    try {
      final response = await _dioClient.put(
        '${ApiConfig.apiVersion}/settings/tax',
        data: request.toJson(),
      );
      
      // Also save to local storage as backup
      await StorageService.setObject(AppConstants.keyTaxSettings, response.data);
      
      return TaxSettingsDto.fromJson(response.data);
    } catch (e) {
      // If API fails, save to local storage only
      final settings = request.toJson();
      await StorageService.setObject(AppConstants.keyTaxSettings, settings);
      return TaxSettingsDto.fromJson(settings);
    }
  }
}

class TaxSettingsDto {
  final bool enabled;
  final double percentage;
  final String label;
  
  TaxSettingsDto({
    required this.enabled,
    required this.percentage,
    required this.label,
  });
  
  factory TaxSettingsDto.fromJson(Map<String, dynamic> json) {
    return TaxSettingsDto(
      enabled: json['enabled'] ?? true,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 10.0,
      label: json['label'] ?? 'Tax',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'percentage': percentage,
      'label': label,
    };
  }
}

class UpdateTaxSettingsRequest {
  final bool enabled;
  final double percentage;
  final String label;
  
  UpdateTaxSettingsRequest({
    required this.enabled,
    required this.percentage,
    required this.label,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'percentage': percentage,
      'label': label,
    };
  }
}
