import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class DashboardService {
  final DioClient _dioClient = DioClient();

  // Get today's sales
  Future<Map<String, dynamic>> getTodaySales() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/today-sales');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  // Get tables occupied
  Future<Map<String, dynamic>> getTablesOccupied() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/tables-occupied');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  // Get dashboard stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/stats');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  // Get pending payments
  Future<Map<String, dynamic>> getPendingPayments() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/pending-payments');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  // Get active orders
  Future<Map<String, dynamic>> getActiveOrders() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/active-orders');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }
}