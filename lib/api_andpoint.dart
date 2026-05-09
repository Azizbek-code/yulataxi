import 'package:yula/core/api/endpoints.dart';
import 'package:yula/config/environment.dart';

sealed class AppAndpoint {
  static String get baseUrl => Endpoints.baseUrl;

  //! auth
  static String get sendOtp => Endpoints.sendOtp;
  static String get verifyOtp => Endpoints.verifyOtp;
  static String get register => Endpoints.register;
  static String get login => Endpoints.login;
  
  static String get sendResetOtp => Endpoints.sendResetOtp;
  static String get verifyResetOtp => Endpoints.verifyResetOtp;
  static String get resetPassword => Endpoints.resetPassword;

  //!user
  static String get userMe => Endpoints.me;
  static const updateUserImg = "/api/user/update-avatar";

  // ! taxi categories
  static String get taxiCategories => Endpoints.categories;

  //!Location Service
  static String get savePassangerServiceFullUrl => "${Environment.wsBaseUrl}/ws/location";

  static String get taxiLocationSaveDriver => Endpoints.saveDriverLocation;

  static const nearbyDrivers = "/drivers/nearby";

  //! chat
  static String get chatList => Endpoints.myChats;

  //! order
  static String get taxiOrderCreate => Endpoints.createOrder;
  static String get orderHistory => Endpoints.myOrders;
}
