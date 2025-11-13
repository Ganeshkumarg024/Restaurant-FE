import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';
import '../models/menu_item_model.dart';
import '../../data/services/category_service.dart';  // Import for CategoryDto

class MenuService {
  final DioClient _dioClient = DioClient();
  
  // Get all menu items
  Future<List<MenuItemModel>> getAllMenuItems() async {
    try {
      final response = await _dioClient.get(ApiConfig.menu);
      final List<dynamic> data = response.data;
      return data.map((json) => MenuItemModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
  
  // Get menu item by ID
  Future<MenuItemModel> getMenuItemById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConfig.menu}/$id');
      return MenuItemModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Create menu item
  Future<MenuItemModel> createMenuItem(MenuItemModel menuItem) async {
    try {
      final response = await _dioClient.post(
        ApiConfig.menu,
        data: menuItem.toJson(),
      );
      return MenuItemModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Update menu item
  Future<MenuItemModel> updateMenuItem(String id, MenuItemModel menuItem) async {
    try {
      final response = await _dioClient.put(
        '${ApiConfig.menu}/$id',
        data: menuItem.toJson(),
      );
      return MenuItemModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Delete menu item
  Future<void> deleteMenuItem(String id) async {
    try {
      await _dioClient.delete('${ApiConfig.menu}/$id');
    } catch (e) {
      rethrow;
    }
  }
  
  // Get all categories - returns CategoryDto from category_service
  Future<List<CategoryDto>> getAllCategories() async {
    try {
      final response = await _dioClient.get('${ApiConfig.menu}/categories');
      final List<dynamic> data = response.data;
      return data.map((json) => CategoryDto.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
