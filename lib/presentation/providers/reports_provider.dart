import 'package:flutter/foundation.dart';

class ReportsProvider with ChangeNotifier {
  double _todaySales = 1250.75;
  double _weeklySales = 175000.0;
  int _totalOrders = 152;
  double _averageOrderValue = 164.47;
  double _taxCollected = 1250.0;
  
  bool _isLoading = false;

  double get todaySales => _todaySales;
  double get weeklySales => _weeklySales;
  int get totalOrders => _totalOrders;
  double get averageOrderValue => _averageOrderValue;
  double get taxCollected => _taxCollected;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> get weeklyData => [
    {'day': 'Mon', 'sales': 20000.0},
    {'day': 'Tue', 'sales': 25000.0},
    {'day': 'Wed', 'sales': 30000.0},
    {'day': 'Thu', 'sales': 45000.0},
    {'day': 'Fri', 'sales': 23000.0},
    {'day': 'Sat', 'sales': 18000.0},
    {'day': 'Sun', 'sales': 26000.0},
  ];

  List<Map<String, dynamic>> get topSellingItems => [
    {'name': 'Paneer Butter Masala', 'sold': 150, 'revenue': 45000.0},
    {'name': 'Chicken Biryani', 'sold': 120, 'revenue': 42000.0},
    {'name': 'Masala Dosa', 'sold': 95, 'revenue': 23750.0},
  ];

  Map<String, double> get paymentMethods => {
    'UPI': 65.0,
    'Card': 25.0,
    'Cash': 10.0,
  };

  Future<void> loadTodayReports() async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadWeeklyReports() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }
}
