import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';

class RestaurantService {
  final DioClient _dioClient = DioClient();
  
  // Get restaurant profile
  Future<RestaurantProfileDto> getRestaurantProfile() async {
    try {
      final response = await _dioClient.get('${ApiConfig.apiVersion}/restaurant/profile');
      return RestaurantProfileDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Update restaurant profile
  Future<RestaurantProfileDto> updateRestaurantProfile(UpdateRestaurantProfileRequest request) async {
    try {
      final response = await _dioClient.put(
        '${ApiConfig.apiVersion}/restaurant/profile',
        data: request.toJson(),
      );
      return RestaurantProfileDto.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  // Upload restaurant logo (web-compatible) - converts to base64
  Future<String> uploadLogoAsBase64(XFile imageFile) async {
    try {
      // Read file as bytes
      final bytes = await imageFile.readAsBytes();
      
      // Convert to base64
      final base64Image = base64Encode(bytes);
      
      // Create data URL (for Image.network to display)
      final mimeType = _getMimeType(imageFile.name);
      return 'data:$mimeType;base64,$base64Image';
    } catch (e) {
      rethrow;
    }
  }
  
  // Helper to get MIME type from filename
  String _getMimeType(String filename) {
    final ext = filename.toLowerCase().split('.').last;
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/png';
    }
  }
  
  // Upload restaurant logo (web-compatible)
  Future<String> uploadLogo(XFile imageFile) async {
    try {
      // Read file as bytes (works on both web and mobile)
      final bytes = await imageFile.readAsBytes();
      
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: imageFile.name,
        ),
      });
      
      final response = await _dioClient.post(
        '${ApiConfig.apiVersion}/restaurant/logo',
        data: formData,
      );
      
      // Backend returns the entire profile object with logoPath
      final responseData = response.data;
      final logoPath = responseData['logoPath'] ?? responseData['logoUrl'];
      
      if (logoPath == null || logoPath.isEmpty) {
        throw Exception('Logo upload succeeded but no path returned');
      }
      
      return logoPath;
    } catch (e) {
      rethrow;
    }
  }
}

class RestaurantProfileDto {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? address;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? gstNumber;
  final String? fssaiLicense;
  final String? logoUrl;
  
  RestaurantProfileDto({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.city,
    this.state,
    this.zipCode,
    this.gstNumber,
    this.fssaiLicense,
    this.logoUrl,
  });
  
  factory RestaurantProfileDto.fromJson(Map<String, dynamic> json) {
    return RestaurantProfileDto(
      id: json['id'],
      name: json['name'] ?? json['restaurantName'],
      email: json['email'] ?? json['ownerEmail'],
      phone: json['phone'] ?? json['ownerPhone'] ?? '',
      address: json['address'],
      city: json['city'],
      state: json['state'],
      zipCode: json['zipCode'],
      gstNumber: json['gstNumber'],
      fssaiLicense: json['fssaiLicense'],
      logoUrl: _buildLogoUrl(json['logoUrl'] ?? json['logoPath']),
    );
  }
  
  // Helper to convert relative path to full URL
  static String? _buildLogoUrl(String? logoPath) {
    if (logoPath == null || logoPath.isEmpty) return null;
    
    // If already a full URL, return as is
    if (logoPath.startsWith('http://') || logoPath.startsWith('https://')) {
      return logoPath;
    }
    
    // Convert relative path to full URL
    // Remove leading ./ if present
    final cleanPath = logoPath.startsWith('./') ? logoPath.substring(2) : logoPath;
    return 'https://restaurant-be-qunu.onrender.com//$cleanPath';
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'gstNumber': gstNumber,
      'fssaiLicense': fssaiLicense,
      'logoUrl': logoUrl,
    };
  }
}

class UpdateRestaurantProfileRequest {
  final String name;
  final String email;
  final String phone;
  final String? address;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? gstNumber;
  final String? fssaiLicense;
  
  UpdateRestaurantProfileRequest({
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.city,
    this.state,
    this.zipCode,
    this.gstNumber,
    this.fssaiLicense,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (zipCode != null) 'zipCode': zipCode,
      if (gstNumber != null) 'gstNumber': gstNumber,
      if (fssaiLicense != null) 'fssaiLicense': fssaiLicense,
    };
  }
}
