import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/constants/app_constants.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  Future<bool> login({
    required String restaurantCode,
    required String username,
    required String password,
    bool syncOffline = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        restaurantCode: restaurantCode,
        username: username,
        password: password,
      );

      _user = response.user;

      // Save tokens and user data to storage
      await StorageService.setString(AppConstants.keyAuthToken, response.accessToken);
      await StorageService.setString(AppConstants.keyRefreshToken, response.refreshToken);
      await StorageService.setString(AppConstants.keyRestaurantCode, restaurantCode);
      await StorageService.setObject(AppConstants.keyUserData, _user!.toJson());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String restaurantName,
    required String ownerName,
    required String ownerEmail,
    required String ownerPhone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.register(
        restaurantName: restaurantName,
        ownerName: ownerName,
        ownerEmail: ownerEmail,
        ownerPhone: ownerPhone,
        password: password,
      );

      _user = response.user;

      // Save tokens and user data to storage
      await StorageService.setString(AppConstants.keyAuthToken, response.accessToken);
      await StorageService.setString(AppConstants.keyRefreshToken, response.refreshToken);
      await StorageService.setObject(AppConstants.keyUserData, _user!.toJson());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    await StorageService.remove(AppConstants.keyUserData);
    await StorageService.remove(AppConstants.keyAuthToken);
    notifyListeners();
  }

  Future<void> loadUser() async {
    final userData = StorageService.getObject(AppConstants.keyUserData);
    if (userData != null) {
      _user = UserModel.fromJson(userData);
      notifyListeners();
    }
  }
}
