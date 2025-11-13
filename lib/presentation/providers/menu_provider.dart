import 'package:flutter/foundation.dart';
import '../../data/models/menu_item_model.dart';
import '../../data/services/menu_service.dart';
import '../../data/services/category_service.dart';
import '../../core/services/database_service.dart';
import '../../core/services/sync_manager.dart';

class MenuProvider with ChangeNotifier {
  final MenuService _menuService = MenuService();
  final CategoryService _categoryService = CategoryService();
  final DatabaseService _databaseService = DatabaseService();
  final SyncManager _syncManager = SyncManager();

  List<MenuItemModel> _menuItems = [];
  List<CategoryDto> _categories = [];
  String _selectedCategoryId = 'all';
  bool _isLoading = false;
  String? _errorMessage;

  List<MenuItemModel> get menuItems => _selectedCategoryId == 'all'
      ? _menuItems
      : _menuItems.where((item) => item.categoryId == _selectedCategoryId).toList();

  List<CategoryDto> get categories => _categories;
  String get selectedCategoryId => _selectedCategoryId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSelectedCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  Future<void> loadMenu() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Try to load from local database first
      _menuItems = await _databaseService.getMenuItems();
      _categories = await _databaseService.getCategories();

      // If no local data or we have internet, sync with backend
      if (_menuItems.isEmpty || await _syncManager.isOnline()) {
        await _syncMenuFromBackend();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load menu: ${e.toString()}';
      debugPrint('MenuProvider.loadMenu error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncMenuFromBackend() async {
    try {
      debugPrint('MenuProvider: Starting backend sync');

      // Load menu items from backend
      final backendMenuItems = await _menuService.getAllMenuItems();
      debugPrint('MenuProvider: Loaded ${backendMenuItems.length} menu items from backend');

      // Load categories from backend
      final backendCategories = await _categoryService.getAllCategories();
      debugPrint('MenuProvider: Loaded ${backendCategories.length} categories from backend');

      // Update local database
      for (var item in backendMenuItems) {
        await _databaseService.insertMenuItem(item);
      }

      for (var category in backendCategories) {
        await _databaseService.insertCategory(category);
      }

      // Update in-memory lists
      _menuItems = backendMenuItems;
      _categories = backendCategories;

      debugPrint('MenuProvider: Backend sync completed successfully');
    } catch (e) {
      // If backend fails, load mock data for development
      debugPrint('MenuProvider: Failed to sync menu from backend: $e');
      debugPrint('MenuProvider: Loading mock data for development');

      // Load mock data
      await _loadMockData();
    }
  }

  Future<void> _loadMockData() async {
    try {
      // Mock categories
      final mockCategories = [
        CategoryDto(id: '1', name: 'Appetizers', displayOrder: 1),
        CategoryDto(id: '2', name: 'Main Course', displayOrder: 2),
        CategoryDto(id: '3', name: 'Desserts', displayOrder: 3),
        CategoryDto(id: '4', name: 'Beverages', displayOrder: 4),
      ];

      // Mock menu items
      final mockMenuItems = [
        MenuItemModel(
          id: '1',
          categoryId: '1',
          name: 'Spring Rolls',
          description: 'Crispy vegetable spring rolls',
          price: 120.0,
          isAvailable: true,
          isVeg: true,
        ),
        MenuItemModel(
          id: '2',
          categoryId: '1',
          name: 'Chicken Wings',
          description: 'Spicy chicken wings',
          price: 180.0,
          isAvailable: true,
          isVeg: false,
        ),
        MenuItemModel(
          id: '3',
          categoryId: '2',
          name: 'Paneer Butter Masala',
          description: 'Creamy paneer curry',
          price: 220.0,
          isAvailable: true,
          isVeg: true,
        ),
        MenuItemModel(
          id: '4',
          categoryId: '2',
          name: 'Chicken Biryani',
          description: 'Aromatic basmati rice with chicken',
          price: 250.0,
          isAvailable: true,
          isVeg: false,
        ),
        MenuItemModel(
          id: '5',
          categoryId: '3',
          name: 'Ras Malai',
          description: 'Sweet cheese dumplings',
          price: 80.0,
          isAvailable: true,
          isVeg: true,
        ),
        MenuItemModel(
          id: '6',
          categoryId: '4',
          name: 'Masala Chai',
          description: 'Spiced tea',
          price: 40.0,
          isAvailable: true,
          isVeg: true,
        ),
      ];

      // Save to database
      for (var category in mockCategories) {
        await _databaseService.insertCategory(category);
      }

      for (var item in mockMenuItems) {
        await _databaseService.insertMenuItem(item);
      }

      // Update in-memory lists
      _categories = mockCategories;
      _menuItems = mockMenuItems;

      debugPrint('MenuProvider: Mock data loaded successfully');
    } catch (e) {
      debugPrint('MenuProvider: Failed to load mock data: $e');
    }
  }

  Future<MenuItemModel> createMenuItem(MenuItemModel menuItem) async {
    try {
      // Add to backend
      final createdItem = await _menuService.createMenuItem(menuItem);

      // Add to local database
      await _databaseService.insertMenuItem(createdItem);

      // Add to in-memory list
      _menuItems.add(createdItem);

      // Queue for sync
      await _syncManager.queueForSync('menu_item', createdItem.id, 'create', createdItem.toJson());

      notifyListeners();
      return createdItem;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<MenuItemModel> updateMenuItem(MenuItemModel menuItem) async {
    try {
      // Update backend
      final updatedItem = await _menuService.updateMenuItem(menuItem.id, menuItem);

      // Update local database
      await _databaseService.insertMenuItem(updatedItem);

      // Update in-memory list
      final index = _menuItems.indexWhere((item) => item.id == menuItem.id);
      if (index != -1) {
        _menuItems[index] = updatedItem;
      }

      // Queue for sync
      await _syncManager.queueForSync('menu_item', updatedItem.id, 'update', updatedItem.toJson());

      notifyListeners();
      return updatedItem;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteMenuItem(String id) async {
    try {
      // Delete from backend
      await _menuService.deleteMenuItem(id);

      // Remove from local database (soft delete by marking as unavailable)
      final item = _menuItems.firstWhere((item) => item.id == id);
      final updatedItem = item.copyWith(isAvailable: false);
      await _databaseService.insertMenuItem(updatedItem);

      // Update in-memory list
      final index = _menuItems.indexWhere((item) => item.id == id);
      if (index != -1) {
        _menuItems[index] = updatedItem;
      }

      // Queue for sync
      await _syncManager.queueForSync('menu_item', id, 'delete', {});

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  MenuItemModel? getItemById(String id) {
    try {
      return _menuItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  CategoryDto? getCategoryById(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }
}
