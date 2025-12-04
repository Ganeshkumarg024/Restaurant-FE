class AppConstants {
  // App Info
  static const String appName = 'The Golden Spoon';
  static const String appVersion = '1.0.0';
  
  // Currency
  static const String currency = '₹';
  static const String currencyCode = 'INR';
  
  // Tax Rates
  static const double cgst = 0.09; // 9%
  static const double sgst = 0.09; // 9%
  static const double gst = 0.10; // 10%
  
  // Order Status
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusPreparing = 'preparing';
  static const String statusReady = 'ready';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
  
  // Payment Methods
  static const String paymentCash = 'cash';
  static const String paymentCard = 'card';
  static const String paymentUPI = 'upi';
  
  // Order Types
  static const String orderDineIn = 'DINE_IN';
  static const String orderTakeaway = 'TAKEAWAY';
  static const String orderDelivery = 'DELIVERY';
  static const String orderQrOrder = 'QR_ORDER';
  
  // Storage Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserData = 'user_data';
  static const String keyRestaurantCode = 'restaurant_code';
  static const String keyDeviceId = 'device_id';
  static const String keyLastSyncTime = 'last_sync_time';
  static const String keyRestaurantProfile = 'restaurant_profile';
  static const String keyPaymentGateways = 'payment_gateways';
  static const String keyTaxSettings = 'tax_settings';
  static const String keyOfflineOrders = 'offline_orders';
  static const String keyThemeMode = 'theme_mode';
  
  // Date Formats
  static const String dateFormat = 'dd MMM, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd MMM, yyyy hh:mm a';
}
