/// 🔐 Password Reset Repository Interface
/// 
/// Domain layer - Business logic uchun contract
abstract class PasswordResetRepository {
  /// Parolni tiklash
  /// 
  /// [email] - User email
  /// [otp] - OTP kod
  /// [newPassword] - Yangi parol
  /// [lang] - Til (uz, ru, en)
  /// 
  /// Returns: Success message agar muvaffaqiyatli bo'lsa
  /// Throws: Exception agar xato bo'lsa
  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String lang,
  });
}





