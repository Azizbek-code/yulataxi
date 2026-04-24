import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/application/auth/auth_repository_impl.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final SecureStorageService secureStorage;

  AuthController({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.forgotPasswordUseCase,
    required this.secureStorage,
  });

  final RxBool isLoading = false.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxString errorMessage = ''.obs;
  final RxBool isAuthenticated = false.obs;
  final RxBool userRegisterCheck = false.obs;

  final RxString userRole = ''.obs; // 'passenger' yoki 'driver'

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppAndpoint.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  @override
  Future<void> onInit() async {
    super.onInit();
    await checkAuthStatus();
  }

  Future<bool> checkAuthStatus() async {
    try {
      final token = await secureStorage.read('access_token');

      if (token == null || token.isEmpty) {
        log("❌ Token topilmadi");
        _clearAuth();
        return false;
      }

      final response = await _dio.get(
        AppAndpoint.userMe,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log("📋 Response status: ${response.statusCode}");
      log("📋 Response data keys: ${response.data.keys}");

      if (response.statusCode == 200 && response.data != null) {
        log("✅ Token haqiqiy");

        // 🆕 Nested response handle qilish
        // Response: {success, message, data: {user: {...}}}
        final responseData = response.data;
        final userData =
            responseData['data']?['user'] ??
            responseData['user'] ??
            responseData;

        log("🔍 Extracted user data: $userData");

        // UserModel yasash va saqlash
        final user = UserModel.fromJson(userData as Map<String, dynamic>);

        log("👤 Parsed user: $user");
        log("🎯 User role: ${user.role}");

        currentUser.value = user;
        userRole.value = user.role ?? 'passenger';

        // SecureStorage'ga ham saqlash (cache)
        await secureStorage.write('userRole', user.role ?? 'passenger');
        await secureStorage.write('userId', user.id);
        await secureStorage.write('userName', user.nameUz);

        log("✅ Auth data saved. Role: ${user.role}");

        isAuthenticated.value = true;
        userRegisterCheck.value = true;
        return true;
      } else {
        log(" Token yaroqsiz: ${response.statusCode}");
        _clearAuth();
        return false;
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        log(" Token expired");
        await secureStorage.delete('access_token');
        Get.toNamed(RoutePath.signIn);
      } else {
        log(" DioException: ${e.message}");
      }
      _clearAuth();
      return false;
    } catch (e, stackTrace) {
      log("❌ checkAuthStatus xato: $e");
      log("❌ StackTrace: $stackTrace");
      _clearAuth();
      return false;
    }
  }

  void _clearAuth() {
    isAuthenticated.value = false;
    userRegisterCheck.value = false;
    currentUser.value = null;
    userRole.value = '';
  }

  Future<void> login(
    String email,
    String password,
    BuildContext context,
  ) async {
    try {
      EasyLoading.show();
      isLoading.value = true;
      errorMessage.value = '';

      final response = await loginUseCase(email, password);
      final user = response.user;

      userRole.value = user.role ?? '';
      
      // ❌ Admin'larni bloklash
      if (user.role == "admin") {
        EasyLoading.dismiss();

        log("⚠️ Noma'lum role: ${user.role}");

        Get.offAllNamed(RoutePath.signInWithPhone);
        Get.snackbar(
          "Nomalum foydalnuvchi",
          "Ma'lumot uchun adminga yozing",
          colorText: AppColors.red,
        );
        await secureStorage.delete("access_token");
        return; // ✅ Davom etmasin
      }
      
      // ✅ Tokenlar va user ma'lumotlarini saqlash
      await secureStorage.write('access_token', response.accessToken);
      await secureStorage.write('refreshToken', response.refreshToken);

      await secureStorage.write('userRole', user.role);
      await secureStorage.write('userId', user.id);
      await secureStorage.write('userName', user.nameUz ?? 'userName  null');

      isAuthenticated.value = true;
      userRegisterCheck.value = true;

      log("✅ Login successful. Role: ${user.role}");
      
      // ✅ Passenger yoki Driver - ikkala role uchun ham home'ga yo'naltirish
      Get.offAllNamed(RoutePath.home);
    } on DioException catch (e) {
      EasyLoading.dismiss();

      // ignore: use_build_context_synchronously
      _handleLoginError(e, context);
    } catch (e) {
      EasyLoading.dismiss();

      log("login catch $e");
      Get.snackbar(
        // ignore: use_build_context_synchronously
        context.l10n!.error,
        "$e",
        colorText: AppColors.red,
      );
      errorMessage.value = e.toString();
    } finally {
      EasyLoading.dismiss();

      isLoading.value = false;
    }
  }

  Future<void> loginWithPhoneNumber({
    required String phoneNumber,
    required String password,
    required BuildContext context,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      log("📤 LOGIN WITH PHONE REQUEST");
      log("📱 Phone: $phoneNumber");
      log("🔑 Password: ${'*' * password.length}");

      EasyLoading.show();

      final response = await loginUseCase.loginPhone(phoneNumber, password);
      EasyLoading.dismiss();

      final userWithPhone = response.user;
      final accessToken = response.accessToken;
      final refreshToken = response.refreshToken;

      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("📥 LOGIN RESPONSE");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("👤 User: $userWithPhone");
      log("👥 Role: ${userWithPhone.role}");
      log("🔑 Access Token: ${accessToken.substring(0, 20)}...");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      
      // ❌ Admin'larni bloklash
      if (userWithPhone.role == "admin") {
        EasyLoading.dismiss();
        log("⚠️ Noma'lum role: ${userWithPhone.role}");
        Get.offAllNamed(RoutePath.signInWithPhone);
        Get.snackbar(
          "Nomalum foydalnuvchi",
          "Ma'lumot uchun adminga yozing",
          colorText: AppColors.red,
        );
        await secureStorage.delete("access_token");
        return; // ✅ Davom etmasin
      }
      
      final user = UserModel.fromUserModelWithPhone(userWithPhone);

      log("Converted user: $user");
      log("Final role: ${user.role}");

      await secureStorage.write('access_token', accessToken);
      await secureStorage.write('refreshToken', refreshToken);

      currentUser.value = user;
      userRole.value = user.role ?? 'passenger';

      // SecureStorage'ga saqlash (cache)
      await secureStorage.write('userRole', user.role ?? 'passenger');
      await secureStorage.write('userId', user.id);
      await secureStorage.write('userName', user.nameUz);

      isAuthenticated.value = true;
      userRegisterCheck.value = true;

      log("All data saved. Role: ${user.role}");

      // ✅ Passenger yoki Driver - ikkala role uchun ham home'ga yo'naltirish
      if (user.isPassenger || user.isDriver) {
        log("${user.role}'ga yo'naltirish");
        Get.offAllNamed(RoutePath.home);
      } else {
        log("⚠️ Noma'lum role: ${user.role}");
        EasyLoading.showError("Noma'lum foydalanuvchi turi");
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      EasyLoading.dismiss();

      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("❌ LOGIN WITH PHONE ERROR");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("🔴 Error type: ${e.type}");
      log("💬 Error message: ${e.message}");
      log("📥 Response status: $code");
      log("📦 Response data: ${e.response?.data}");
      log("🌐 Request URL: ${e.requestOptions.uri}");
      log("📤 Request data: ${e.requestOptions.data}");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      final message = e.response?.data?['message'] ?? 'Xatolik yuz berdi';

      if (code == 400) {
        log("⚠️ 400: Bad request - $message");
        Get.snackbar(
          'Xato',
          message,
          backgroundColor: AppColors.red,
          colorText: AppColors.white,
        );
      } else if (code == 401) {
        log("⚠️ 401: Parol noto'g'ri");
        Get.snackbar(
          'Xato',
          'Parol noto\'g\'ri',
          backgroundColor: AppColors.red,
          colorText: AppColors.white,
        );
      } else if (code == 404) {
        log("⚠️ 404: User topilmadi");
        Get.snackbar(
          "User topilmadi",
          "Ro'yxatdan o'tmagan. Iltimos ro'yxatdan o'ting",
          backgroundColor: AppColors.green,
          colorText: AppColors.white,
          duration: const Duration(seconds: 5),
        );
      } else {
        log("⚠️ $code: Unknown error");
        Get.snackbar(
          'Xato',
          message,
          backgroundColor: AppColors.red,
          colorText: AppColors.white,
        );
      }

      errorMessage.value = e.toString();
    } catch (e, stackTrace) {
      EasyLoading.dismiss();
      log("❌ Unexpected error: $e");
      log("❌ StackTrace: $stackTrace");

      Get.snackbar(
        // ignore: use_build_context_synchronously
        context.l10n!.error,
        "Xatolik: $e",
        colorText: AppColors.red,
      );
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgotPassword({
    required String email,
    required String lang,
    required BuildContext context,
  }) async {
    try {
      final response = await forgotPasswordUseCase.call(email, lang);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          context.l10n!.send,
          response.message,
          colorText: AppColors.green,
        );
        Get.toNamed(RoutePath.resetPassword, arguments: {'email': email});
      } else {
        Get.snackbar(
          context.l10n!.error,
          response.message,
          colorText: AppColors.red,
        );
      }
    } catch (e) {
      log("Error in forgotPassword: $e");
      Get.snackbar(
        // ignore: use_build_context_synchronously
        context.l10n!.error,
        context.l10n!.errorResponse,
        colorText: AppColors.red,
      );
    }
  }

  Future<void> logout({required BuildContext context}) async {
    try {
      isLoading.value = true;
      await logoutUseCase();

      // 🔐 Barcha ma'lumotlarni o'chirish
      await secureStorage.delete('access_token');
      await secureStorage.delete('refreshToken');
      await secureStorage.delete('userRole');
      await secureStorage.delete('userId');
      await secureStorage.delete('userName');

      _clearAuth();

      Get.snackbar('Logged out', '🔒 You have been logged out');
      Get.offAllNamed(RoutePath.signIn);
    } catch (e) {
      log('❌ Logout error: $e');
      _clearAuth();
    } finally {
      isLoading.value = false;
    }
  }

  /// login xatolarini boshqarish
  void _handleLoginError(DioException e, BuildContext context) {
    final code = e.response?.statusCode;

    if (code == 400) {
      Get.snackbar(
        context.l10n!.error,
        context.l10n!.error400,
        colorText: AppColors.red,
      );
    } else if (code == 401) {
      Get.snackbar(
        context.l10n!.error,
        context.l10n!.error401,
        colorText: AppColors.red,
      );
    } else if (code == 404) {
      Get.snackbar("User not found", "Ro'yxatdan o'tmagan ro'yxatdan o'ting");
    } else {
      Get.snackbar(
        context.l10n!.error,
        context.l10n!.errorResponse,
        colorText: AppColors.red,
      );
    }

    errorMessage.value = e.toString();
  }

  bool get isPassenger => userRole.value == 'passenger';
  bool get isDriver => userRole.value == 'driver';
}
