import 'dart:developer';
import 'package:yula/core/all_file_path/all_file_path.dart';

class AuthRemoteDataSource {
  final Dio dio;
  AuthRemoteDataSource(this.dio);

  Future<LoginWithPhoneResponseModel> login({
    required String phone,
    required String password,
  }) async {
    log("📤 LOGIN REQUEST: {phone: $phone}");

    final response = await dio.post(
      Endpoints.login,
      data: {'phone': phone, 'password': password},
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return LoginWithPhoneResponseModel.fromJson(response.data);
    } else {
      throw Exception(response.data['message'] ?? 'Login failed');
    }
  }

  Future<void> sendOtp(String phone, String lang) async {
    // Documentation 1.1 uses only phone, but keeping lang as it might be supported
    final response = await dio.post(Endpoints.sendOtp, data: {'phone': phone, 'language': lang});
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.data['message'] ?? 'Failed to send OTP');
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    final response = await dio.post(Endpoints.verifyOtp, data: {'phone': phone, 'otp': otp});
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.data['message'] ?? 'OTP verification failed');
    }
  }

  Future<LoginResponseModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String lang,
  }) async {
    final response = await dio.post(Endpoints.register, data: {
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'language': lang, // Matches Doc 1.5
    });

    if (response.statusCode == 201 || response.statusCode == 200) {
      return LoginResponseModel.fromJson(response.data);
    } else {
      throw Exception(response.data['message'] ?? 'Registration failed');
    }
  }

  Future<void> sendResetOtp(String phone, String lang) async {
    final response = await dio.post(Endpoints.sendResetOtp, data: {'phone': phone, 'language': lang});
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.data['message'] ?? 'Failed to send reset OTP');
    }
  }

  Future<void> verifyResetOtp(String phone, String otp) async {
    final response = await dio.post(Endpoints.verifyResetOtp, data: {'phone': phone, 'otp': otp});
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.data['message'] ?? 'Reset OTP verification failed');
    }
  }

  Future<void> resetPassword(String phone, String password) async {
    final response = await dio.post(Endpoints.resetPassword, data: {
      'phone': phone, 
      'new_password': password // Matches Doc 1.8
    });
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.data['message'] ?? 'Password reset failed');
    }
  }
}
