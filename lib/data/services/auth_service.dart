import '../../core/api/dio_client.dart';
import '../../core/api/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  final DioClient _dioClient = DioClient();

  Future<AuthResponse> login({
    required String restaurantCode,
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.auth}/login',
        data: {
          'restaurantCode': restaurantCode,
          'username': username,
          'password': password,
        },
      );

      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> register({
    required String restaurantName,
    required String ownerName,
    required String ownerEmail,
    required String ownerPhone,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.auth}/register',
        data: {
          'restaurantName': restaurantName,
          'ownerName': ownerName,
          'ownerEmail': ownerEmail,
          'ownerPhone': ownerPhone,
          'password': password,
        },
      );

      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> googleLogin({
    required String email,
    required String name,
    required String googleId,
    required String idToken,
  }) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.auth}/google',
        data: {
          'email': email,
          'name': name,
          'googleId': googleId,
          'idToken': idToken,
        },
      );

      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<AuthResponse> refreshToken(String refreshToken) async {
    try {
      final response = await _dioClient.post(
        '${ApiConfig.auth}/refresh',
        data: {'refreshToken': refreshToken},
      );
      
      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dioClient.get('${ApiConfig.auth}/me');
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final UserModel user;
  final TenantModel tenant;
  
  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.tenant,
  });
  
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      user: UserModel.fromJson(json['user']),
      tenant: TenantModel.fromJson(json['tenant']),
    );
  }
}

class TenantModel {
  final String id;
  final String restaurantName;
  final String restaurantCode;
  final String ownerEmail;
  final String ownerName;
  final String? address;
  final String? city;
  final String subscriptionPlan;
  final String subscriptionStatus;
  final DateTime? trialEndDate;
  
  TenantModel({
    required this.id,
    required this.restaurantName,
    required this.restaurantCode,
    required this.ownerEmail,
    required this.ownerName,
    this.address,
    this.city,
    required this.subscriptionPlan,
    required this.subscriptionStatus,
    this.trialEndDate,
  });
  
  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: json['id'],
      restaurantName: json['restaurantName'],
      restaurantCode: json['restaurantCode'],
      ownerEmail: json['ownerEmail'],
      ownerName: json['ownerName'],
      address: json['address'],
      city: json['city'],
      subscriptionPlan: json['subscriptionPlan'],
      subscriptionStatus: json['subscriptionStatus'],
      trialEndDate: json['trialEndDate'] != null 
          ? DateTime.parse(json['trialEndDate']) 
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantName': restaurantName,
      'restaurantCode': restaurantCode,
      'ownerEmail': ownerEmail,
      'ownerName': ownerName,
      'address': address,
      'city': city,
      'subscriptionPlan': subscriptionPlan,
      'subscriptionStatus': subscriptionStatus,
      'trialEndDate': trialEndDate?.toIso8601String(),
    };
  }
}
