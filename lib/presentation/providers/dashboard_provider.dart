import 'package:flutter/foundation.dart';
import '../../data/services/dashboard_service.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();

  double _todaySales = 0.0;
  int _activeOrdersCount = 0;
  int _pendingPaymentsCount = 0;
  int _tablesOccupied = 0;
  Map<String, dynamic> _dashboardStats = {};

  bool _isLoading = false;
  String? _errorMessage;

  double get todaySales => _todaySales;
  int get activeOrdersCount => _activeOrdersCount;
  int get pendingPaymentsCount => _pendingPaymentsCount;
  int get tablesOccupied => _tablesOccupied;
  Map<String, dynamic> get dashboardStats => _dashboardStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      debugPrint('DashboardProvider: Loading dashboard data from APIs');

      // Load all dashboard data in parallel
      final results = await Future.wait([
        _dashboardService.getTodaySales(),
        _dashboardService.getActiveOrders(),
        _dashboardService.getPendingPayments(),
        _dashboardService.getTablesOccupied(),
        _dashboardService.getDashboardStats(),
      ]);

      // Process results
      final todaySalesData = results[0] as Map<String, dynamic>;
      final activeOrdersData = results[1] as Map<String, dynamic>;
      final pendingPaymentsData = results[2] as Map<String, dynamic>;
      final tablesOccupiedData = results[3] as Map<String, dynamic>;
      final dashboardStatsData = results[4] as Map<String, dynamic>;

      // Extract values with safe parsing
      _todaySales = (todaySalesData['totalSales'] as num?)?.toDouble() ?? 0.0;
      _activeOrdersCount = (activeOrdersData['count'] as num?)?.toInt() ?? 0;
      _pendingPaymentsCount = (pendingPaymentsData['count'] as num?)?.toInt() ?? 0;
      _tablesOccupied = (tablesOccupiedData['occupied'] as num?)?.toInt() ?? 0;
      _dashboardStats = dashboardStatsData;

      debugPrint('DashboardProvider: Loaded data - Sales: ₹$_todaySales, Active: $_activeOrdersCount, Pending: $_pendingPaymentsCount, Tables: $_tablesOccupied');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load dashboard data: ${e.toString()}';
      debugPrint('DashboardProvider: Failed to load dashboard data: $e');

      // Load fallback data
      _loadFallbackData();
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadFallbackData() {
    _todaySales = 24126.36;
    _activeOrdersCount = 7;
    _pendingPaymentsCount = 0;
    _tablesOccupied = 3;
    _dashboardStats = {
      'totalOrders': 45,
      'totalRevenue': 125000.0,
      'averageOrderValue': 2777.78,
    };

    debugPrint('DashboardProvider: Loaded fallback dashboard data');
  }
}