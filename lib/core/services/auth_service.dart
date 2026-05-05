import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../storage/token_storage.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  Future<bool> login(String phone, String password) async {
    try {
      final response = await _apiClient.post(
        Endpoints.login,
        data: {'phone': phone, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        await _tokenStorage.saveTokens(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'],
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearTokens();
    await _apiClient.clearAuthToken();
  }

  Future<bool> checkAuth() async {
    return await _tokenStorage.isLoggedIn();
  }
}
