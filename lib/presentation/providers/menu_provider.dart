import 'package:flutter/foundation.dart';
import '../../data/models/menu_item_model.dart';
import '../../core/services/mock_data_service.dart';

class MenuProvider with ChangeNotifier {
  List<MenuItemModel> _menuItems = [];
  String _selectedCategory = 'All';
  bool _isLoading = false;
  String? _errorMessage;

  List<MenuItemModel> get menuItems => _selectedCategory == 'All'
      ? _menuItems
      : _menuItems.where((item) => item.category == _selectedCategory).toList();

  List<String> get categories {
    final categories = _menuItems.map((item) => item.category).toSet().toList();
    categories.insert(0, 'All');
    return categories;
  }

  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> loadMenu() async {
    _isLoading = true;
    notifyListeners();

    try {
      final mockData = MockDataService.getMockMenu();
      _menuItems = mockData.map((json) => MenuItemModel.fromJson(json)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  MenuItemModel? getItemById(String id) {
    try {
      return _menuItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }
}
