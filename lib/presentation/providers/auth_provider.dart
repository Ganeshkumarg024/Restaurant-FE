import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../core/services/storage_service.dart';
import '../../core/constants/app_constants.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  Future<bool> login({
    required String restaurantCode,
    required String email,
    required String password,
    bool syncOffline = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Mock authentication (replace with actual API call)
      if (email.isNotEmpty && password.isNotEmpty) {
        _user = UserModel(
          id: '1',
          name: 'John Doe',
          email: email,
          role: 'staff',
          restaurantCode: restaurantCode,
        );

        // Save to storage
        await StorageService.setString(AppConstants.keyRestaurantCode, restaurantCode);
        await StorageService.setObject(AppConstants.keyUserData, _user!.toJson());

        _isLoading = false;
        notifyListeners();
        return true;
      }

      throw Exception('Invalid credentials');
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
