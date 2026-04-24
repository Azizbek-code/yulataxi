sealed class AppAndpoint {
  static const baseUrl = "https://yulla.uz";

  //! auth
  static const otpVerify = "/otp/verify";
  static const register = "/auth/register";
  static const email = "/auth/login/email";
  static const phone = "/auth/login/phone";

  //!
  static const authForgotPassword = "/auth/forgot-password";

  //!user
  static const userMe = "/users/me";
  static const updateUserImg = "/api/user/update-avatar";

  // ! taxi categories
  static const taxiCategories = '/taxi-categories';

  //!Location Service
  static const savePassangerServiceFullUrl = "wss://yulla.uz/ws/location";

  static const taxiLocationSaveDriver = "/api/location/save-driver-location";

  static const nearbyDrivers = "/drivers/nearby";

  //! chat
  static const chatList = "/chat/list";

  //! order
  static const taxiOrderCreate = '/orders/create';
  static const orderHistory = "/orders/my";
}
