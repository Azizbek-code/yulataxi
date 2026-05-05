import 'package:yula/core/all_file_path/all_file_path.dart';

abstract class AuthRepository {
  Future<LoginWithPhoneResponseModel> login(String phone, String password);
  
  // Register flow
  Future<void> sendOtp(String phone, String lang);
  Future<void> verifyOtp(String phone, String otp);
  Future<LoginResponseModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String lang,
  });

  // Reset flow
  Future<void> sendResetOtp(String phone, String lang);
  Future<void> verifyResetOtp(String phone, String otp);
  Future<void> resetPassword(String phone, String password);

  bool isDriver({required String role});
  Future<void> logout();
  Future<String?> getAccessToken();
}
