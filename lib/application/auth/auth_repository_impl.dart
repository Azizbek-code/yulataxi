import 'dart:developer';

import 'package:yula/core/all_file_path/all_file_path.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;
  String _role = "passenger";

  AuthRepositoryImpl(this.remoteDataSource, this.secureStorage);
  @override
  Future<LoginResponseModel> login(String email, String password) async {
    final response = await remoteDataSource.loginWithEmail(
      email: email,
      password: password,
    );
    log("response login email \n $response");
    await secureStorage.write('access_token', response.accessToken);
    await secureStorage.write('refresh_token', response.refreshToken);

    return response;
  }

  @override
  Future<void> logout() async {
    await secureStorage.clear();
  }

  @override
  Future<String?> getAccessToken() => secureStorage.read('access_token');
  @override
  Future<LoginWithPhoneResponseModel> loginWithPhone(
    String phone,
    String password,
  ) async {
    final response = await remoteDataSource.loginWithPhone(
      phone: phone,
      password: password,
    );
    await secureStorage.write('access_token', response.accessToken);
    await secureStorage.write('refreshToken', response.refreshToken);
    _role = response.user.role!;
    log("user role ${response.user.role!}");
    return response;
  }

  @override
  Future<ForgotPasswordResponseModel> forgotPassword({
    required String email,
    required String lang,
  }) async {
    try {
      final response = await remoteDataSource.forgotPassword(
        email: email,
        lang: lang,
      );
      log("response result ${response.message}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response;
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else {
        throw Exception('Forgot password failed: ${response.message}');
      }
    } catch (e) {
      log("Error in forgotPassword: $e");
      rethrow;
    }
  }

  @override
  bool isDriver({required String role}) {
    if (_role == "driver") {
      return true;
    } else {
      return false;
    }
  }
}

/// todo login3
class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  Future<LoginResponseModel> call(String email, String password) {
    return repository.login(email, password);
  }

  Future<LoginWithPhoneResponseModel> loginPhone(
    String phone,
    String password,
  ) {
    return repository.loginWithPhone(phone, password);
  }
}

class ForgotPasswordUseCase {
  final AuthRepository repository;
  ForgotPasswordUseCase(this.repository);

  Future<ForgotPasswordResponseModel> call(String email, String lang) {
    return repository.forgotPassword(email: email, lang: lang);
  }
}

class LogoutUseCase {
  final AuthRepository repository;
  LogoutUseCase(this.repository);

  Future<void> call() {
    return repository.logout();
  }
}
