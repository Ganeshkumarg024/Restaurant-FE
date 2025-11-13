import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/services/connectivity_service.dart';

class ConnectivityProvider with ChangeNotifier {
  final ConnectivityService _connectivityService = ConnectivityService();

  bool _isOnline = true;
  ConnectivityResult _connectivityResult = ConnectivityResult.wifi;

  bool get isOnline => _isOnline;
  ConnectivityResult get connectivityResult => _connectivityResult;

  ConnectivityProvider() {
    _initConnectivity();
    _listenToConnectivityChanges();
  }

  Future<void> _initConnectivity() async {
    try {
      _connectivityResult = await _connectivityService.getCurrentConnectivity();
      _isOnline = _connectivityResult != ConnectivityResult.none;
      notifyListeners();
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
    }
  }

  void _listenToConnectivityChanges() {
    _connectivityService.connectivityStream.listen((ConnectivityResult result) {
      _connectivityResult = result;
      _isOnline = result != ConnectivityResult.none;
      notifyListeners();
    });
  }

  Future<void> checkConnectivity() async {
    await _initConnectivity();
  }
}