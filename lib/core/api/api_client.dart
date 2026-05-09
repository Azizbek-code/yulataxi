import 'package:dio/dio.dart';
import '../services/secure_storage_service.dart';
import 'interceptors.dart';
import 'endpoints.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  late Dio _dio;
  final _secureStorage = SecureStorageService();

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Interceptorlarni qo'sh
    _dio.interceptors.add(TokenInterceptor(_secureStorage));
    _dio.interceptors.add(LoggingInterceptor());
    _dio.interceptors.add(ErrorHandlingInterceptor());
  }

  Dio get dio => _dio;

  // GET
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get(path, queryParameters: queryParameters, options: options);
  }

  // POST
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post(path, data: data, queryParameters: queryParameters, options: options);
  }

  // PUT
  Future<Response> put(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.put(path, data: data, options: options);
  }

  // PATCH
  Future<Response> patch(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.patch(path, data: data, options: options);
  }

  // DELETE
  Future<Response> delete(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.delete(path, data: data, options: options);
  }

  // Authorization Header qo'sh
  Future<void> setAuthToken(String token) async {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    await _secureStorage.write('access_token', token);
  }

  // Token olib tashlash
  Future<void> clearAuthToken() async {
    _dio.options.headers.remove('Authorization');
    await _secureStorage.delete('access_token');
    await _secureStorage.delete('refresh_token');
  }
}
