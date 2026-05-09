import 'package:yula/config/environment.dart';

class Endpoints {
  static const String _prefix = '/api';
  static String get baseUrl => Environment.apiBaseUrl;
  static String get wsUrl => Environment.wsBaseUrl;

  // ========== AUTH ==========
  static const String sendOtp = '$_prefix/auth/send-otp';
  static const String verifyOtp = '$_prefix/auth/verify-otp';
  static const String register = '$_prefix/auth/register';
  static const String login = '$_prefix/auth/login';
  static const String refresh = '$_prefix/auth/refresh';
  static const String sendResetOtp = '$_prefix/auth/send-reset-otp';
  static const String verifyResetOtp = '$_prefix/auth/verify-reset-otp';
  static const String resetPassword = '$_prefix/auth/reset-password';

  // ========== USER ==========
  static const String me = '$_prefix/users/me';
  static const String updateMe = '$_prefix/users/me';
  static const String updateProfile = '$_prefix/users/me';
  static const String updateUserImg = '$_prefix/user/update-avatar';

  // ========== DRIVER ==========
  static const String driverMe = '$_prefix/drivers/me';
  static const String updateDriverMe = '$_prefix/drivers/me';
  static const String driverStats = '$_prefix/drivers/me/stats';
  static const String driverDocuments = '$_prefix/drivers/me/documents';

  // ========== ORDERS ==========
  static const String createOrder = '$_prefix/orders/create';
  static const String myOrders = '$_prefix/orders/my';
  static String orderById(String id) => '$_prefix/orders/$id';
  static String updateOrderStatus(String id) => '$_prefix/orders/update-status/$id';
  static String acceptOrder(String orderId, String driverId) =>
      '$_prefix/orders/accept/$orderId/$driverId';
  static String completeOrder(String id) => '$_prefix/orders/complete/$id';
  static const String activeOrders = '$_prefix/orders/active';

  // ========== LOCATION ==========
  static const String saveDriverLocation = '$_prefix/location/save-driver-location';
  static const String activeDrivers = '$_prefix/location/active-drivers';
  static String getDriverLocation(String driverId) =>
      '$_prefix/location/driver/$driverId';

  // ========== PAYMENTS ==========
  static const String myPayments = '$_prefix/payments/my';
  static String paymentByOrder(String orderId) => '$_prefix/payments/order/$orderId';
  static const String createPayment = '$_prefix/payments/create';

  // ========== CATEGORIES ==========
  static const String categories = '$_prefix/taxi-categories';

  // ========== REVIEWS ==========
  static const String reviews = '$_prefix/reviews';
  static const String myReviews = '$_prefix/reviews/my';
  static const String createReview = '$_prefix/reviews/create';

  // ========== CARDS ==========
  static const String cards = '$_prefix/cards';
  static const String myCards = '$_prefix/cards/my';
  static String setDefaultCard(String id) => '$_prefix/cards/$id/default';
  static String deleteCard(String id) => '$_prefix/cards/$id';
  static const String addCard = '$_prefix/cards';

  // ========== CHAT ==========
  static const String createChat = '$_prefix/chat/create';
  static const String sendMessage = '$_prefix/chat/message/send';
  static const String chatMessages = '$_prefix/chat/messages';
  static const String myChats = '$_prefix/chat/list';

  // ========== PROMO CODES ==========
  static const String validatePromo = '$_prefix/promo/validate';
  static const String applyPromo = '$_prefix/promo/apply';

  // ========== NOTIFICATIONS ==========
  static const String deviceToken = '$_prefix/notifications/device-token';
  static String deleteDeviceToken(String token) => '$_prefix/notifications/device-token/$token';
  static const String myNotifications = '$_prefix/notifications/my';
  static String markAsRead(String id) => '$_prefix/notifications/$id/read';
  static const String markAllAsRead = '$_prefix/notifications/read-all';
  static String deleteNotification(String id) => '$_prefix/notifications/$id';
}
