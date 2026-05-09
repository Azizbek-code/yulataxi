import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/application/auth/auth_repository_impl.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/services/fcm_service.dart';
import 'package:yula/features/orders/order_socket_service.dart';

class AuthController extends GetxController {
  final AuthRepository authRepository;
  final SecureStorageService secureStorage;
  final Dio _dio = Get.find<Dio>();

  AuthController({
    required this.authRepository,
    required this.secureStorage,
  });

  final RxBool isLoading = false.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxString errorMessage = ''.obs;
  final RxBool isAuthenticated = false.obs;
  final RxBool userRegisterCheck = false.obs;

  final RxString userRole = ''.obs; // 'passenger' yoki 'driver'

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

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;
        final userData = responseData['data']?['user'] ?? responseData['user'] ?? responseData;
        final user = UserModel.fromJson(userData as Map<String, dynamic>);

        currentUser.value = user;
        userRole.value = user.role ?? 'passenger';

        await secureStorage.write('userRole', user.role ?? 'passenger');
        await secureStorage.write('userId', user.id);
        await secureStorage.write('userName', user.nameUz);

        isAuthenticated.value = true;
        userRegisterCheck.value = true;

        // Init FCM
        await FcmService.init(accessToken: token, lang: globalL10n);

        // Init Order Socket
        Get.find<OrderSocketService>().init(userId: user.id);
        Get.find<SocketService>().connect(token);

        return true;
      } else {
        _clearAuth();
        return false;
      }
    } catch (e) {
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

  // --- NEW AUTH FLOW ---

  Future<void> loginWithPhone({
    required String phone,
    required String password,
    required BuildContext context,
  }) async {
    try {
      isLoading.value = true;
      EasyLoading.show();

      final response = await authRepository.login(phone, password);
      
      currentUser.value = response.user;
      userRole.value = response.user.role ?? 'passenger';
      isAuthenticated.value = true;
      userRegisterCheck.value = true;

      // Init FCM
      final token = await secureStorage.read('access_token');
      if (token != null) {
        await FcmService.init(accessToken: token, lang: globalL10n);
        Get.find<OrderSocketService>().init(userId: response.user.id);
        Get.find<SocketService>().connect(token);
      }

      Get.offAllNamed(RoutePath.home);
      EasyLoading.dismiss();
    } catch (e) {
      EasyLoading.dismiss();
      log("Login error: $e");
      Get.snackbar('Xato', e.toString().replaceAll('Exception: ', ''), backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // Registration Flow
  Future<void> sendRegisterOtp(String phone, BuildContext context) async {
    try {
      isLoading.value = true;
      EasyLoading.show();
      await authRepository.sendOtp(phone, globalL10n);
      EasyLoading.dismiss();
      Get.toNamed(RoutePath.verifyCode, arguments: {'email': phone, 'type': 'register'});
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar('Xato', e.toString().replaceAll('Exception: ', ''), backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyRegisterOtp(String phone, String otp) async {
    try {
      isLoading.value = true;
      EasyLoading.show();
      await authRepository.verifyOtp(phone, otp);
      EasyLoading.dismiss();
      // After verification, proceed to actual registration (collect name, email, password)
      Get.toNamed(RoutePath.signUp, arguments: {'phone': phone});
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar('Xato', 'OTP noto\'g\'ri yoki muddati o\'tgan', backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completeRegistration({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      EasyLoading.show();
      final response = await authRepository.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
        lang: globalL10n,
      );
      
      currentUser.value = response.user;
      userRole.value = response.user.role ?? 'passenger';
      isAuthenticated.value = true;
      userRegisterCheck.value = true;

      // Init FCM
      final token = await secureStorage.read('access_token');
      if (token != null) {
        await FcmService.init(accessToken: token, lang: globalL10n);
        Get.find<OrderSocketService>().init(userId: response.user.id);
        Get.find<SocketService>().connect(token);
      }

      EasyLoading.dismiss();
      Get.offAllNamed(RoutePath.home);
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar('Xato', e.toString().replaceAll('Exception: ', ''), backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // Reset Flow
  Future<void> sendResetOtp(String phone) async {
    try {
      isLoading.value = true;
      EasyLoading.show();
      await authRepository.sendResetOtp(phone, globalL10n);
      EasyLoading.dismiss();
      Get.toNamed(RoutePath.verifyCode, arguments: {'email': phone, 'type': 'reset'});
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar('Xato', e.toString().replaceAll('Exception: ', ''), backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyResetOtp(String phone, String otp) async {
    try {
      isLoading.value = true;
      EasyLoading.show();
      await authRepository.verifyResetOtp(phone, otp);
      EasyLoading.dismiss();
      Get.toNamed(RoutePath.resetPassword, arguments: {'phone': phone});
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar('Xato', 'OTP noto\'g\'ri', backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword(String phone, String newPassword) async {
    try {
      isLoading.value = true;
      EasyLoading.show();
      await authRepository.resetPassword(phone, newPassword);
      EasyLoading.dismiss();
      Get.offAllNamed(RoutePath.signInWithPhone);
      Get.snackbar('Muvaffaqiyatli', 'Parol yangilandi. Endi kirishingiz mumkin', backgroundColor: AppColors.green, colorText: AppColors.white);
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar('Xato', e.toString().replaceAll('Exception: ', ''), backgroundColor: AppColors.red, colorText: AppColors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout({required BuildContext context}) async {
    try {
      isLoading.value = true;
      
      final token = await secureStorage.read('access_token');
      if (token != null) await FcmService.logout(accessToken: token);

      await authRepository.logout();
      _clearAuth();
      Get.offAllNamed(RoutePath.signInWithPhone);
    } catch (e) {
      _clearAuth();
    } finally {
      isLoading.value = false;
    }
  }

  bool get isPassenger => userRole.value == 'passenger';
  bool get isDriver => userRole.value == 'driver';
}
