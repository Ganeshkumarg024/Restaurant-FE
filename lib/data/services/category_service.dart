import 'package:flutter/foundation.dart';
import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class CategoryService {
  final DioClient _dioClient = DioClient();
  
  // Get all categories
  Future<List<CategoryDto>> getAllCategories({bool activeOnly = true}) async {
    try {
      debugPrint('CategoryService: Fetching categories from ${ApiConfig.categories}');
      final response = await _dioClient.get(
        ApiConfig.categories,
        queryParameters: {'activeOnly': activeOnly},
      );
      debugPrint('CategoryService: Response status: ${response.statusCode}');
      final List<dynamic> data = response.data;
      debugPrint('CategoryService: Received ${data.length} categories');
      return data.map((json) => CategoryDto.fromJson(json)).toList();
    } catch (e) {
      debugPrint('CategoryService: Error fetching categories: $e');
      rethrow;
    }
  }
  
  // Get category by ID
  Future<CategoryDto> getCategoryById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConfig.categories}/$id');
      return CategoryDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Create category
  Future<CategoryDto> createCategory(CreateCategoryRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiConfig.categories,
        data: request.toJson(),
      );
      return CategoryDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Update category
  Future<CategoryDto> updateCategory(
    String id,
    UpdateCategoryRequest request,
  ) async {
    try {
      final response = await _dioClient.put(
        '${ApiConfig.categories}/$id',
        data: request.toJson(),
      );
      return CategoryDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Delete category
  Future<void> deleteCategory(String id) async {
    try {
      await _dioClient.delete('${ApiConfig.categories}/$id');
    } catch (e) {
      rethrow;
    }
  }
  
  // Update display order
  Future<CategoryDto> updateDisplayOrder(String id, int displayOrder) async {
    try {
      final response = await _dioClient.patch(
        '${ApiConfig.categories}/$id/reorder',
        queryParameters: {'displayOrder': displayOrder},
      );
      return CategoryDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}

class CategoryDto {
  final String id;
  final String name;
  final int displayOrder;
  final bool? isActive;
  
  CategoryDto({
    required this.id,
    required this.name,
    required this.displayOrder,
    this.isActive,
  });
  
  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'],
      name: json['name'],
      displayOrder: json['displayOrder'],
      isActive: json['isActive'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayOrder': displayOrder,
      if (isActive != null) 'isActive': isActive,
    };
  }
}

class CreateCategoryRequest {
  final String name;
  final int? displayOrder;
  
  CreateCategoryRequest({
    required this.name,
    this.displayOrder,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (displayOrder != null) 'displayOrder': displayOrder,
    };
  }
}

class UpdateCategoryRequest {
  final String name;
  final int? displayOrder;
  final bool? isActive;
  
  UpdateCategoryRequest({
    required this.name,
    this.displayOrder,
    this.isActive,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (isActive != null) 'isActive': isActive,
    };
  }
}
