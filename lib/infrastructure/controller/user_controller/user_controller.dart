import 'dart:developer';

import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:get/get.dart';

import 'package:yula/application/auth/user_repository.dart';

class UserController extends GetxController {
  final UserRepository repository;
  UserController(this.repository);

  RxString name = ''.obs;
  RxString email = ''.obs;
  RxString avatar = ''.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }

  Future<void> fetchUser() async {
    try {
      isLoading.value = true;

      final userData = await repository.getUserProfile();

      // ✅ Backend dan "data" va "user" ni ichidan olish kerak
      final user = userData['data']?['user'];

      if (user != null) {
        name.value = user['name_uz'] ?? '';
        email.value = user['email'] ?? '';
        avatar.value = user['profile_photo'] ?? '';

        log("👤 name: ${name.value}");
        log("📧 email: ${email.value}");
        log("🖼️ avatar: ${avatar.value}");
      } else {
        log("⚠️ user object topilmadi, mock tekshirilmoqda");
        final token = await repository.secureStorage.read('access_token');
        if (token != null && token.contains('mock')) {
          name.value = await repository.secureStorage.read('userName') ?? "Mock User";
          email.value = await repository.secureStorage.read('userEmail') ?? "mock@example.com";
          log("✅ Mock user data set: ${name.value}");
        }
      }
    } catch (e) {
      log("❌ Xatolik fetchUser: $e");
      // Fallback to mock on error
      name.value = await repository.secureStorage.read('userName') ?? "Azizbek";
      email.value = await repository.secureStorage.read('userEmail') ?? "azizbek@example.com";
    } finally {
      isLoading.value = false;
    }
  }
}
