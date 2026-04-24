import 'dart:developer';

import 'package:yula/core/all_file_path/all_file_path.dart';

class UserRemoteDataSource {
  final Dio dio;
  final SecureStorageService secureStorage;

  UserRemoteDataSource({required this.dio, required this.secureStorage});

  Future<Map<String, dynamic>> fetchUserProfile() async {
    final token = await secureStorage.read('access_token');
    log("UserRemoteDataSource >>>>>  get acces token $token  ");
    final response = await dio.get(
      '/users/me',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200) {
      /// log("data ===  ${response.data}");
      return response.data;
    } else {
      throw Exception('Failed to fetch user profile');
    }
  }
}
