import 'package:flutter/foundation.dart';
import '../../data/models/category_model.dart';
import '../../data/services/category_service.dart';
import '../../core/services/database_service.dart';
import '../../core/services/sync_manager.dart';

class CategoryProvider with ChangeNotifier {
  final CategoryService _categoryService = CategoryService();
  final DatabaseService _databaseService = DatabaseService();
  final SyncManager _syncManager = SyncManager();

  List<CategoryDto> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryDto> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories({bool activeOnly = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Always try to sync with backend first when online
      if (await _syncManager.isOnline()) {
        await _syncCategoriesFromBackend(activeOnly);
      } else {
        // Load from local database when offline
        try {
          _categories = await _databaseService.getCategories();
        } catch (dbError) {
          debugPrint('Local database load failed: $dbError');
          _categories = [];
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Failed to load categories: $e');

      // Fallback to local data on error
      try {
        _categories = await _databaseService.getCategories();
      } catch (localError) {
        debugPrint('Local database fallback failed: $localError');
        _categories = [];
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncCategoriesFromBackend(bool activeOnly) async {
    try {
      debugPrint('Fetching categories from backend...');
      final backendCategories = await _categoryService.getAllCategories(activeOnly: activeOnly);
      debugPrint('Received ${backendCategories.length} categories from backend');

      // Update in-memory list first (this is what matters for the UI)
      _categories = backendCategories;
      debugPrint('Categories synced successfully: ${_categories.length} categories');

      // Try to update local database (ignore failures on web)
      try {
        for (var category in backendCategories) {
          await _databaseService.insertCategory(category);
        }
        debugPrint('Categories saved to local database');
      } catch (dbError) {
        debugPrint('Local database save failed (expected on web): $dbError');
        // This is OK - we still have the data in memory
      }
    } catch (e) {
      debugPrint('Failed to sync categories from backend: $e');
      rethrow;
    }
  }

  Future<CategoryDto> createCategory(CreateCategoryRequest request) async {
    try {
      final createdCategory = await _categoryService.createCategory(request);

      // Add to local database
      await _databaseService.insertCategory(createdCategory);

      // Add to in-memory list
      _categories.add(createdCategory);

      // Queue for sync
      await _syncManager.queueForSync('category', createdCategory.id, 'create', createdCategory.toJson());

      notifyListeners();
      return createdCategory;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<CategoryDto> updateCategory(String id, UpdateCategoryRequest request) async {
    try {
      final updatedCategory = await _categoryService.updateCategory(id, request);

      // Update local database
      await _databaseService.insertCategory(updatedCategory);

      // Update in-memory list
      final index = _categories.indexWhere((category) => category.id == id);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }

      // Queue for sync
      await _syncManager.queueForSync('category', updatedCategory.id, 'update', updatedCategory.toJson());

      notifyListeners();
      return updatedCategory;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _categoryService.deleteCategory(id);

      // Remove from local database (soft delete by marking as inactive)
      final category = _categories.firstWhere((cat) => cat.id == id);
      final updatedCategory = CategoryDto(
        id: category.id,
        name: category.name,
        displayOrder: category.displayOrder,
        isActive: false,
      );
      await _databaseService.insertCategory(updatedCategory);

      // Update in-memory list
      final index = _categories.indexWhere((cat) => cat.id == id);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }

      // Queue for sync
      await _syncManager.queueForSync('category', id, 'delete', {});

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<CategoryDto> updateDisplayOrder(String id, int displayOrder) async {
    try {
      final updatedCategory = await _categoryService.updateDisplayOrder(id, displayOrder);

      // Update local database
      await _databaseService.insertCategory(updatedCategory);

      // Update in-memory list
      final index = _categories.indexWhere((category) => category.id == id);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }

      // Queue for sync
      await _syncManager.queueForSync('category', updatedCategory.id, 'update', updatedCategory.toJson());

      notifyListeners();
      return updatedCategory;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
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