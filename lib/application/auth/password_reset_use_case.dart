import 'package:yula/domain/auth/repositories/password_reset_repository.dart';

/// 🔐 Password Reset Use Case
/// 
/// Application layer - Business logic
class PasswordResetUseCase {
  final PasswordResetRepository _repository;

  PasswordResetUseCase(this._repository);

  /// Parolni tiklash
  /// 
  /// Validation va business logic shu yerda
  Future<String> call({
    required String email,
    required String otp,
    required String newPassword,
    required String lang,
  }) async {
    // Validation
    if (email.isEmpty) {
      throw Exception('Email kiritilmagan');
    }

    if (otp.isEmpty || otp.length < 4) {
      throw Exception('OTP kod noto\'g\'ri');
    }

    if (newPassword.isEmpty || newPassword.length < 6) {
      throw Exception('Parol kamida 6 ta belgidan iborat bo\'lishi kerak');
    }

    // Repository orqali API chaqirish
    return await _repository.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
      lang: lang,
    );
  }
}





