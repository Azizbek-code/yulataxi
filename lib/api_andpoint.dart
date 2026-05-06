import 'package:yula/core/api/endpoints.dart';

sealed class AppAndpoint {
  static const baseUrl = Endpoints.baseUrl;

  //! auth
  static const sendOtp = Endpoints.sendOtp;
  static const verifyOtp = Endpoints.verifyOtp;
  static const register = Endpoints.register;
  static const login = Endpoints.login;
  
  static const sendResetOtp = Endpoints.sendResetOtp;
  static const verifyResetOtp = Endpoints.verifyResetOtp;
  static const resetPassword = Endpoints.resetPassword;

  //!user
  static const userMe = Endpoints.me;
  static const updateUserImg = "/api/user/update-avatar"; // Missing in new Endpoints

  // ! taxi categories
  static const taxiCategories = Endpoints.categories;

  //!Location Service
  static const savePassangerServiceFullUrl = "wss://yulla.uz/ws/location";

  static const taxiLocationSaveDriver = Endpoints.saveDriverLocation;

  static const nearbyDrivers = "/drivers/nearby"; // Missing in new Endpoints

  //! chat
  static const chatList = Endpoints.myChats;

  //! order
  static const taxiOrderCreate = Endpoints.createOrder;
  static const orderHistory = Endpoints.myOrders;
}
