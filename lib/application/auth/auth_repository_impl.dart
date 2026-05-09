import 'dart:developer';
import 'package:yula/core/all_file_path/all_file_path.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl(this.remoteDataSource, this.secureStorage);

  @override
  Future<LoginWithPhoneResponseModel> login(String phone, String password) async {
    final response = await remoteDataSource.login(
      phone: phone,
      password: password,
    );
    await _saveTokens(response.accessToken, response.refreshToken);
    await secureStorage.write('userRole', response.user.role ?? 'passenger');
    await secureStorage.write('userId', response.user.id);
    await secureStorage.write('userName', response.user.nameUz ?? '');
    return response;
  }

  @override
  Future<void> sendOtp(String phone, String lang) async {
    await remoteDataSource.sendOtp(phone, lang);
  }

  @override
  Future<void> verifyOtp(String phone, String otp) async {
    await remoteDataSource.verifyOtp(phone, otp);
  }

  @override
  Future<LoginResponseModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String lang,
  }) async {
    final response = await remoteDataSource.register(
      name: name,
      phone: phone,
      email: email,
      password: password,
      lang: lang,
    );
    await _saveTokens(response.accessToken, response.refreshToken);
    await secureStorage.write('userRole', response.user.role ?? 'passenger');
    await secureStorage.write('userId', response.user.id);
    await secureStorage.write('userName', response.user.nameUz ?? '');
    return response;
  }

  @override
  Future<void> sendResetOtp(String phone, String lang) async {
    await remoteDataSource.sendResetOtp(phone, lang);
  }

  @override
  Future<void> verifyResetOtp(String phone, String otp) async {
    await remoteDataSource.verifyResetOtp(phone, otp);
  }

  @override
  Future<void> resetPassword(String phone, String password) async {
    await remoteDataSource.resetPassword(phone, password);
  }

  Future<void> _saveTokens(String access, String refresh) async {
    await secureStorage.write('access_token', access);
    await secureStorage.write('refresh_token', refresh);
  }

  @override
  Future<void> logout() async {
    await secureStorage.clear();
  }

  @override
  Future<String?> getAccessToken() => secureStorage.read('access_token');

  @override
  bool isDriver({required String role}) {
    return role == "driver";
  }
}

class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  Future<LoginWithPhoneResponseModel> loginPhone(String phone, String password) {
    return repository.login(phone, password);
  }
}

class LogoutUseCase {
  final AuthRepository repository;
  LogoutUseCase(this.repository);

  Future<void> call() {
    return repository.logout();
  }
}
