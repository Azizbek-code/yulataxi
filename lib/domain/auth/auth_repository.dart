import 'dart:io';

abstract class AuthRepository {
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String lang,
    File? photoPath,
  });
}
