import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:yula/api_andpoint.dart';
import 'package:yula/domain/auth/repositories/password_reset_repository.dart';

/// 🔐 Password Reset Repository Implementation
/// 
/// Infrastructure layer - API bilan bog'lanish
class PasswordResetRepositoryImpl implements PasswordResetRepository {
  final Dio _dio;

  PasswordResetRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String lang,
  }) async {
    try {
      log(" Email: $email");
      log(" OTP: $otp");
      log("New password length: ${newPassword.length}");

      final requestData = {
        "email": email,
        "otp": otp,
        "newPassword": newPassword,
        "lang": lang,
      };

      log("Request body: $requestData");

      final response = await _dio.post(
        '/auth/reset-password',
        data: requestData,
      );

      log(" Status: ${response.statusCode}");
      log(" Response: ${response.data}");

      final statusCode = response.statusCode ?? 0;
      final success = response.data['success'] ?? false;
      final message = response.data['message'] ?? 'Password updated';

      if (success == true && (statusCode == 200 || statusCode == 201)) {
        log("✅ SUCCESS: Parol muvaffaqiyatli yangilandi");
        return message;
      } else {
        log("⚠️ FAILED: success=$success, message=$message");
        throw Exception(message);
      }
    } on DioException catch (e) {
      log("❌ DioException in resetPassword");
      log("🔴 Error type: ${e.type}");
      log("💬 Error message: ${e.message}");

      final response = e.response;

      if (response != null) {
        log("📥 Response status: ${response.statusCode}");
        log("📦 Response data: ${response.data}");

        final message = response.data?['message'] ?? 'Something went wrong';
        throw Exception(message);
      } else {
        log("⚠️ No response from server");
        throw Exception('Server bilan bog\'lanishda xatolik');
      }
    } catch (e, s) {
      log("Error: $e");
      log("Stacktrace: $s");
      throw Exception('Noma\'lum xatolik yuz berdi');
    }
  }
}





