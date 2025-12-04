import 'package:flutter/foundation.dart';
import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class DashboardService {
  final DioClient _dioClient = DioClient();

  // Get today's sales
  Future<Map<String, dynamic>> getTodaySales() async {
    try {
      debugPrint('DashboardService: Calling getTodaySales API');
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/today-sales');
      debugPrint('DashboardService: getTodaySales response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      debugPrint('DashboardService: getTodaySales error: $e');
      rethrow;
    }
  }

  // Get tables occupied
  Future<Map<String, dynamic>> getTablesOccupied() async {
    try {
      debugPrint('DashboardService: Calling getTablesOccupied API');
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/tables-occupied');
      debugPrint('DashboardService: getTablesOccupied response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      debugPrint('DashboardService: getTablesOccupied error: $e');
      rethrow;
    }
  }

  // Get dashboard stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      debugPrint('DashboardService: Calling getDashboardStats API');
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/stats');
      debugPrint('DashboardService: getDashboardStats response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      debugPrint('DashboardService: getDashboardStats error: $e');
      rethrow;
    }
  }

  // Get pending payments
  Future<Map<String, dynamic>> getPendingPayments() async {
    try {
      debugPrint('DashboardService: Calling getPendingPayments API');
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/pending-payments');
      debugPrint('DashboardService: getPendingPayments response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      debugPrint('DashboardService: getPendingPayments error: $e');
      rethrow;
    }
  }

  // Get active orders
  Future<Map<String, dynamic>> getActiveOrders() async {
    try {
      debugPrint('DashboardService: Calling getActiveOrders API');
      final response = await _dioClient.get('${ApiConfig.apiVersion}/dashboard/active-orders');
      debugPrint('DashboardService: getActiveOrders response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      debugPrint('DashboardService: getActiveOrders error: $e');
      rethrow;
    }
  }
}