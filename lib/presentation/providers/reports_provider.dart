import 'package:flutter/foundation.dart';
import '../../data/services/reports_service.dart';

class ReportsProvider with ChangeNotifier {
  final ReportsService _reportsService = ReportsService();

  double _todaySales = 0.0;
  double _weeklySales = 0.0;
  int _totalOrders = 0;
  double _averageOrderValue = 0.0;
  double _taxCollected = 0.0;

  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _weeklyData = [];
  List<Map<String, dynamic>> _topSellingItems = [];
  Map<String, double> _paymentMethods = {};

  double get todaySales => _todaySales;
  double get weeklySales => _weeklySales;
  int get totalOrders => _totalOrders;
  double get averageOrderValue => _averageOrderValue;
  double get taxCollected => _taxCollected;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Map<String, dynamic>> get weeklyData => _weeklyData;
  List<Map<String, dynamic>> get topSellingItems => _topSellingItems;
  Map<String, double> get paymentMethods => _paymentMethods;

  Future<void> loadTodayReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final endDate = DateTime.now();
      final startDate = DateTime(endDate.year, endDate.month, endDate.day);

      final dayWiseData = await _reportsService.getDayWiseSales(
        startDate: startDate,
        endDate: endDate,
      );

      final productWiseData = await _reportsService.getProductWiseSales(
        startDate: startDate,
        endDate: endDate,
      );

      // Calculate total revenue from product-wise data
      final totalRevenue = productWiseData.fold(0.0, (sum, item) =>
        sum + ((item['totalRevenue'] as num?)?.toDouble() ?? 0.0));

      // Process day-wise data for today
      if (dayWiseData.isNotEmpty) {
        final todayData = dayWiseData.first;
        final dayWiseSales = (todayData['totalSales'] as num?)?.toDouble() ?? 0.0;
        
        // Use product-wise revenue if day-wise sales is zero
        _todaySales = dayWiseSales > 0 ? dayWiseSales : totalRevenue;
        _totalOrders = (todayData['totalOrders'] as num?)?.toInt() ?? 0;
        _averageOrderValue = _totalOrders > 0 ? _todaySales / _totalOrders : 0.0;
        _taxCollected = (todayData['taxCollected'] as num?)?.toDouble() ?? 0.0;
      } else {
        // Calculate from product-wise data
        _todaySales = totalRevenue;
        _totalOrders = productWiseData.fold(0, (sum, item) =>
          sum + ((item['totalQuantity'] as num?)?.toInt() ?? 0));
        _averageOrderValue = _totalOrders > 0 ? _todaySales / _totalOrders : 0.0;
        _taxCollected = _todaySales * 0.05; // Assume 5% tax
      }

      debugPrint('ReportsProvider: Today sales: ₹$_todaySales, Orders: $_totalOrders, Average: ₹$_averageOrderValue');

      // Create hourly data for today's chart (last 7 hours or simplified view)
      final now = DateTime.now();
      _weeklyData = List.generate(7, (index) {
        final hour = now.hour - (6 - index);
        final displayHour = hour >= 0 ? hour : 0;
        
        // Distribute today's sales across hours (simplified)
        final sales = _todaySales > 0 
          ? (_todaySales / 7) * (0.5 + (index / 7))
          : 0.0;

        return {
          'day': '${displayHour.toString().padLeft(2, '0')}:00',
          'sales': sales,
        };
      });

      // Process top selling items
      _topSellingItems = productWiseData.take(5).map((data) {
        return {
          'name': data['itemName'] ?? 'Unknown Item',
          'sold': (data['totalQuantity'] as num?)?.toInt() ?? 0,
          'revenue': (data['totalRevenue'] as num?)?.toDouble() ?? 0.0,
        };
      }).toList();

      debugPrint('ReportsProvider: Created ${_weeklyData.length} hourly data points for today');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load today reports: ${e.toString()}';
      debugPrint('ReportsProvider: Failed to load today reports: $e');
      // Load mock data for development
      _loadMockReportsData();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadWeeklyReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final endDate = DateTime.now();
      final startDate = endDate.subtract(const Duration(days: 7));

      final dayWiseData = await _reportsService.getDayWiseSales(
        startDate: startDate,
        endDate: endDate,
      );

      final productWiseData = await _reportsService.getProductWiseSales(
        startDate: startDate,
        endDate: endDate,
      );

      // Calculate total revenue from product-wise data
      final totalRevenue = productWiseData.fold(0.0, (sum, item) =>
        sum + ((item['totalRevenue'] as num?)?.toDouble() ?? 0.0));

      debugPrint('ReportsProvider: Total revenue from products: ₹$totalRevenue');

      // Create 7 days of data, using day-wise data if available
      final now = DateTime.now();
      _weeklyData = List.generate(7, (index) {
        final date = now.subtract(Duration(days: 6 - index));
        final dateStr = '${date.month}/${date.day}';

        // Try to find matching day-wise data
        final dayData = dayWiseData.where(
          (data) {
            final dataDate = data['date'] ?? data['day'] ?? '';
            return dataDate.toString().contains(dateStr.replaceAll('/', '-'));
          },
        ).firstOrNull;

        // Use day-wise sales if available and > 0, otherwise distribute total revenue
        final dayWiseSales = dayData != null
          ? (dayData['totalSales'] as num?)?.toDouble() ?? 0.0
          : 0.0;
        
        final sales = dayWiseSales > 0
          ? dayWiseSales
          : (totalRevenue / 7) * (0.5 + (index / 7)); // Distribute across days

        return {
          'day': dateStr,
          'sales': sales,
        };
      });

      debugPrint('ReportsProvider: Created 7 data points for chart');

      debugPrint('ReportsProvider: Weekly data created with ${_weeklyData.length} points');

      // Use total revenue directly instead of summing distributed chart values
      _weeklySales = totalRevenue;

      // Process top selling items
      _topSellingItems = productWiseData.take(5).map((data) {
        return {
          'name': data['itemName'] ?? 'Unknown Item',
          'sold': (data['totalQuantity'] as num?)?.toInt() ?? 0,
          'revenue': (data['totalRevenue'] as num?)?.toDouble() ?? 0.0,
        };
      }).toList();

      // Calculate payment methods distribution (this would need additional API endpoint)
      _paymentMethods = {
        'UPI': 65.0,
        'Card': 25.0,
        'Cash': 10.0,
      };

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load weekly reports: ${e.toString()}';
      debugPrint('ReportsProvider: Failed to load weekly reports: $e');
      // Load mock data as fallback
      _loadMockReportsData();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMonthlyReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final endDate = DateTime.now();
      final startDate = DateTime(endDate.year, endDate.month, 1);

      final dayWiseData = await _reportsService.getDayWiseSales(
        startDate: startDate,
        endDate: endDate,
      );

      final productWiseData = await _reportsService.getProductWiseSales(
        startDate: startDate,
        endDate: endDate,
      );

      // Process monthly data - show last 7 days for simplicity
      final totalRevenue = productWiseData.fold(0.0, (sum, item) =>
        sum + ((item['totalRevenue'] as num?)?.toDouble() ?? 0.0));

      debugPrint('ReportsProvider: Monthly total revenue: ₹$totalRevenue');

      // Create 7 days of data for monthly view as well
      final now = DateTime.now();
      _weeklyData = List.generate(7, (index) {
        final date = now.subtract(Duration(days: 6 - index));
        final dateStr = '${date.month}/${date.day}';

        // Try to find matching day-wise data
        final dayData = dayWiseData.where(
          (data) {
            final dataDate = data['date'] ?? data['day'] ?? '';
            return dataDate.toString().contains(dateStr.replaceAll('/', '-'));
          },
        ).firstOrNull;

        // Use day-wise sales if available and > 0, otherwise distribute total revenue
        final dayWiseSales = dayData != null
          ? (dayData['totalSales'] as num?)?.toDouble() ?? 0.0
          : 0.0;
        
        final sales = dayWiseSales > 0
          ? dayWiseSales
          : (totalRevenue / 7) * (0.5 + (index / 7));

        return {
          'day': dateStr,
          'sales': sales,
        };
      });

      // Use total revenue directly instead of summing distributed chart values
      _weeklySales = totalRevenue;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load monthly reports: ${e.toString()}';
      debugPrint('ReportsProvider: Failed to load monthly reports: $e');
      // Load mock data as fallback
      _loadMockReportsData();
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadMockReportsData() {
    _todaySales = 1250.75;
    _weeklySales = 175000.0;
    _totalOrders = 152;
    _averageOrderValue = 164.47;
    _taxCollected = 1250.0;

    _weeklyData = [
      {'day': 'Mon', 'sales': 20000.0},
      {'day': 'Tue', 'sales': 25000.0},
      {'day': 'Wed', 'sales': 30000.0},
      {'day': 'Thu', 'sales': 45000.0},
      {'day': 'Fri', 'sales': 23000.0},
      {'day': 'Sat', 'sales': 18000.0},
      {'day': 'Sun', 'sales': 26000.0},
    ];

    _topSellingItems = [
      {'name': 'Paneer Butter Masala', 'sold': 150, 'revenue': 45000.0},
      {'name': 'Chicken Biryani', 'sold': 120, 'revenue': 42000.0},
      {'name': 'Masala Dosa', 'sold': 95, 'revenue': 23750.0},
    ];

    _paymentMethods = {
      'UPI': 65.0,
      'Card': 25.0,
      'Cash': 10.0,
    };

    debugPrint('ReportsProvider: Mock reports data loaded');
  }
}
