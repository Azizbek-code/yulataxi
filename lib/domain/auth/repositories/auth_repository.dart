import 'package:yula/core/all_file_path/all_file_path.dart';

abstract class AuthRepository {
  Future<LoginResponseModel> login(String email, String password);
  Future<LoginWithPhoneResponseModel> loginWithPhone(
    String email,
    String password,
  );
  Future<ForgotPasswordResponseModel> forgotPassword({
    required String email,
    required String lang,
  });
  bool isDriver({required String role});
  Future<void> logout();
  Future<String?> getAccessToken();
}
