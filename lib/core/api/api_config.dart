class ApiConfig {
  static const String baseUrl = 'https://restaurant-be-qunu.onrender.com/';
  static const String apiVersion = '/api';
  
  // Endpoints
  static const String auth = '$apiVersion/auth';
  static const String menu = '$apiVersion/menu';
  static const String orders = '$apiVersion/orders';
  static const String categories = '$apiVersion/categories';
  static const String billing = '$apiVersion/billing';
  static const String sync = '$apiVersion/sync';
  static const String subscription = '$apiVersion/subscription';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static const String authHeader = 'Authorization';
  static const String deviceIdHeader = 'X-Device-Id';
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
}
