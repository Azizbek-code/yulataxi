import 'dart:developer';

import 'package:get/get_navigation/get_navigation.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class AuthRemoteDataSource {
  final Dio dio;
  AuthRemoteDataSource(this.dio);

  Future<LoginResponseModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final url = '${AppAndpoint.baseUrl}/auth/login/email';

    final response = await dio.post(
      url,
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return LoginResponseModel.fromJson(response.data);
    } else if (response.statusCode == 409) {
      throw Exception('User already exists');
    } else {
      throw Exception('Login failed: ${response.statusCode}');
    }
  }

  Future<LoginWithPhoneResponseModel> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    // ✅ Phone formatni to'g'rilash (+ va bo'shliqlarni olib tashlash)
    // final cleanPhone = phone.replaceAll('+', '').replaceAll(' ', '');

    final url = '${AppAndpoint.baseUrl}/auth/login/phone';

    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    log("📤 LOGIN PHONE API REQUEST");
    log("");
    log("🌐 URL: $url");
    //log("📱 Phone: $phone → $cleanPhone");
    log("🔑 Password: ${'*' * password.length}");
    log("📦 Request body: {phone: $phone, password: ***}");
    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

    final response = await dio.post(
      url,
      data: {'phone': phone, 'password': password},
    );

    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    log("📥 LOGIN PHONE API RESPONSE");
    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    log("✅ Status: ${response.statusCode}");
    log("📦 Response data: ${response.data}");
    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

    if (response.statusCode == 201 || response.statusCode == 200) {
      return LoginWithPhoneResponseModel.fromJson(response.data);
    } else if (response.statusCode == 409) {
      throw Exception('User already exists');
    } else {
      throw Exception('Login failed: ${response.statusCode}');
    }
  }

  Future<LoginResponseModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String lang,
    String? photoPath,
  }) async {
    final url = '${AppAndpoint.baseUrl}/auth/register';

    // ✅ Phone formatni to'g'rilash (+ belgisini olib tashlash)
    final cleanPhone = phone.replaceAll('+', '').replaceAll(' ', '');

    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    log("📤 REGISTER REQUEST (AuthRemoteDataSource)");
    log("👤 Name: $name");
    log("📱 Phone: $phone → $cleanPhone");
    log("📧 Email: $email");
    log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

    final formData = FormData.fromMap({
      'name': name,
      'phone': cleanPhone, // ✅ + belgisiz
      'email': email,
      'password': password,
      'lang': lang,
      if (photoPath != null) 'photo': await MultipartFile.fromFile(photoPath),
    });

    final response = await dio.post(url, data: formData);

    log("📥 Response status: ${response.statusCode}");
    log("📦 Response data: ${response.data}");

    if (response.statusCode == 201 || response.statusCode == 200) {
      return LoginResponseModel.fromJson(response.data);
    } else if (response.statusCode == 409) {
      throw Exception('User already exists');
    } else {
      throw Exception('Registration failed: ${response.statusCode}');
    }
  }

  /// asosiy ishlaydigan forgot password shu
  Future<ForgotPasswordResponseModel> forgotPassword({
    required String email,
    required String lang,
  }) async {
    try {
      await EasyLoading.show();

      final url = '${AppAndpoint.baseUrl}/auth/forgot-password';
      log(
        "Sending forgot password request to $url with email: $email, l10n: $lang",
      );

      final response = await dio.post(
        url,
        data: {'email': email, 'lang': lang},
      );

      log("Server response: ${response.data}");
      log("Server response: ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        await EasyLoading.dismiss();

        Get.toNamed(RoutePath.resetPassword, arguments: {'email': email});
        //EasyLoading.show();
        return response.data;
      } else if (response.statusCode == 404) {
        await EasyLoading.dismiss();

        EasyLoading.showInfo(response.data);
        throw Exception('User not found');
      } else {
        await EasyLoading.dismiss();
        throw Exception(
          'Forgot password failed: AuthRemoteDataSource ##### ${response.statusCode}',
        );
      }
    } catch (e) {
      await EasyLoading.dismiss();

      log("Error in forgotPassword: AuthRemoteDataSource ---- $e");
      rethrow;
    }
  }
}
