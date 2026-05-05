class Endpoints {
  // 🔴 MUHIM: Serveringizning IP/domenini kiriting!
  static const String baseUrl = 'https://yulla.uz';
  // static const String baseUrl = 'http://192.168.1.100:3000';

  // ========== AUTH ==========
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String sendResetOtp = '/auth/send-reset-otp';
  static const String verifyResetOtp = '/auth/verify-reset-otp';
  static const String resetPassword = '/auth/reset-password';

  // ========== USER ==========
  static const String me = '/users/me';
  static const String updateMe = '/users/me';
  static const String updateProfile = '/users/me';

  // ========== DRIVER ==========
  static const String driverMe = '/drivers/me';
  static const String updateDriverMe = '/drivers/me';
  static const String driverStats = '/drivers/me/stats';
  static const String driverDocuments = '/drivers/me/documents';

  // ========== ORDERS ==========
  static const String createOrder = '/orders/create';
  static const String myOrders = '/orders/my';
  static String orderById(String id) => '/orders/$id';
  static String updateOrderStatus(String id) => '/orders/update-status/$id';
  static String acceptOrder(String orderId, String driverId) =>
      '/orders/accept/$orderId/$driverId';
  static String completeOrder(String id) => '/orders/complete/$id';
  static const String activeOrders = '/orders/active';

  // ========== LOCATION ==========
  static const String saveDriverLocation = '/location/save-driver-location';
  static const String activeDrivers = '/location/active-drivers';
  static String getDriverLocation(String driverId) =>
      '/location/driver/$driverId';

  // ========== PAYMENTS ==========
  static const String myPayments = '/payments/my';
  static String paymentByOrder(String orderId) => '/payments/order/$orderId';
  static const String createPayment = '/payments/create';

  // ========== CATEGORIES ==========
  static const String categories = '/taxi-categories';

  // ========== REVIEWS ==========
  static const String reviews = '/reviews';
  static const String myReviews = '/reviews/my';
  static const String createReview = '/reviews/create';

  // ========== CARDS ==========
  static const String cards = '/cards';
  static const String myCards = '/cards/my';
  static String setDefaultCard(String id) => '/cards/$id/default';
  static String deleteCard(String id) => '/cards/$id';
  static const String addCard = '/cards';

  // ========== CHAT ==========
  static const String createChat = '/chat/create';
  static const String sendMessage = '/chat/message/send';
  static const String chatMessages = '/chat/messages';
  static const String myChats = '/chat/list';

  // ========== PROMO CODES ==========
  static const String validatePromo = '/promo/validate';
  static const String applyPromo = '/promo/apply';

  // ========== WEBSOCKET ==========
  static const String wsUrl = 'wss://yulla.uz'; // baseUrl o'rniga ws:// ishlat
  // static const String wsUrl = 'ws://192.168.1.100:3000';
}
