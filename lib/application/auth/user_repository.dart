import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart' as GetsNackbar;
import 'package:yula/core/all_file_path/all_file_path.dart';

class UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppAndpoint.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  UserRepository(this.remoteDataSource, this.secureStorage);

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final profile = await remoteDataSource.fetchUserProfile();
      log("user data >>>>>>>>> $profile");

      await secureStorage.write('userName', profile['name_uz']);
      await secureStorage.write('userEmail', profile['email']);
      await secureStorage.write('userImage', profile['profile_photo'] ?? '');

      return profile;
    } catch (e, s) {
      log("error get user data $s");
      log("error get user data $e");

      return {
        'name': await secureStorage.read('userName') ?? 'Null',
        'email': await secureStorage.read('userEmail') ?? 'unknown@mail.com',
        'avatar': await secureStorage.read('userImage') ?? '',
      };
    }
  }

  // Future<String?> updateUserAvatar(File imageFile) async {
  //   try {
  //     final fileName = imageFile.path.split('/').last;

  //     final formData = FormData.fromMap({
  //       'avatar': await MultipartFile.fromFile(
  //         imageFile.path,
  //         filename: fileName,
  //       ),
  //     });

  //     final token = await secureStorage.read('token');

  //     final response = await _dio.post(
  //       AppAndpoint.updateUserImg,
  //       data: formData,
  //       options: Options(
  //         headers: {
  //           'Authorization': 'Bearer $token',
  //           'Content-Type': 'multipart/form-data',
  //         },
  //       ),
  //     );

  //     if (response.statusCode == 200 && response.data['success'] == true) {
  //       final newAvatarUrl = response.data['data']['profile_photo'];
  //       await secureStorage.write('userImage', newAvatarUrl);
  //       return newAvatarUrl;
  //     }

  //     if (response.statusCode == 409) {
  //       Get.snackbar(
  //         "Ma'lumot yangilanmadi",
  //         "Foydalanuvchi  yangi ma'lumot kiriting",
  //       );
  //     } else {
  //       log('❌ Serverdan xatolik: ${response.data}');
  //       return null;
  //     }
  //   } on DioException catch (e) {
  //     log('❌ DioException: ${e.response?.data ?? e.message}');
  //     return null;
  //   } catch (e) {
  //     log('❌ Avatar upload error: $e');
  //     return null;
  //   }
  // }

  Future<bool> updateUserProfile({
    required String name,
    required String email,
    String? password,
    File? photo,
  }) async {
    try {
      final token = await secureStorage.read('access_token');
      if (token == null) {
        log(" token yoq  topilmadi");
        return false;
      }

      final formData = FormData.fromMap({
        'name': name,
        'email': email,
        if (password != null && password.isNotEmpty) 'password': password,
        if (photo != null)
          'photo': await MultipartFile.fromFile(
            photo.path,
            filename: photo.path.split('/').last,
          ),
      });

      final response = await _dio.put(
        AppAndpoint.userMe,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log("put response: ${response.data}");

      if (response.statusCode == 200 && response.data['success'] == true) {
        final updated = response.data['data'];
        await secureStorage.write('userName', updated['name_uz']);
        await secureStorage.write('userEmail', updated['email']);
        await secureStorage.write('userImage', updated['profile_photo'] ?? '');

        log("profile update ${updated['name_uz']}");
        Get.snackbar("Yangilandi ", "Ok hammasi");
        return true;
      } else {
        log(" xato: ${response.data}");
        return false;
      }
    } on DioException catch (e) {
      log(" dio xato: ${e.response?.data ?? e.message}");
      return false;
    } catch (e) {
      log("update error: $e");
      return false;
    }
  }
}
