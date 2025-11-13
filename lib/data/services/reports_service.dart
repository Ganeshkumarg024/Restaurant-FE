import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class ReportsService {
  final DioClient _dioClient = DioClient();

  // Get day-wise sales report
  Future<List<Map<String, dynamic>>> getDayWiseSales({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _dioClient.get(
        '${ApiConfig.apiVersion}/reports/day-wise',
        queryParameters: {
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        },
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Get product-wise sales report
  Future<List<Map<String, dynamic>>> getProductWiseSales({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _dioClient.get(
        '${ApiConfig.apiVersion}/reports/product-wise',
        queryParameters: {
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        },
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }
}