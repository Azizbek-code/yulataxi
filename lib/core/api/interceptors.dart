import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'endpoints.dart';

class TokenInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;

  TokenInterceptor(this._storage);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Har so'rovga token qo'sh
    final token = await _storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Access token eskirgan, yangilash kerak
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken != null) {
        try {
          final refreshResponse = await Dio().post(
            '${Endpoints.baseUrl}${Endpoints.refresh}',
            data: {'refresh_token': refreshToken},
            options: Options(contentType: Headers.jsonContentType),
          );

          final newAccessToken = refreshResponse.data['data']['access_token'];
          final newRefreshToken = refreshResponse.data['data']['refresh_token'];

          // Yangi tokenlarni saqlash
          await _storage.write(key: 'access_token', value: newAccessToken);
          await _storage.write(key: 'refresh_token', value: newRefreshToken);

          // Asl so'rovni qayta yuborish
          final requestOptions = err.requestOptions;
          requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

          final response = await Dio().request(
            requestOptions.path,
            options: Options(method: requestOptions.method),
            data: requestOptions.data,
            queryParameters: requestOptions.queryParameters,
            cancelToken: requestOptions.cancelToken,
            onReceiveProgress: requestOptions.onReceiveProgress,
            onSendProgress: requestOptions.onSendProgress,
          );
          return handler.resolve(response);
        } catch (e) {
          // Refresh ham failed, login o'rniga qaytarish
          return handler.reject(err);
        }
      }
    }
    handler.next(err);
  }
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('🔵 REQUEST: ${options.method} ${options.path}');
    print('   Headers: ${options.headers}');
    if (options.data != null) print('   Data: ${options.data}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('🟢 RESPONSE [${response.statusCode}]: ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('🔴 ERROR: ${err.message}');
    handler.next(err);
  }
}

class ErrorHandlingInterceptor extends Interceptor {
  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    String errorMessage = 'Xatolik yuz berdi';

    if (err.type == DioExceptionType.connectionTimeout) {
      errorMessage = 'Ulanish timeout';
    } else if (err.type == DioExceptionType.receiveTimeout) {
      errorMessage = 'Javob timeout';
    } else if (err.response?.statusCode == 404) {
      errorMessage = 'Endpoint topilmadi';
    } else if (err.response?.statusCode == 500) {
      errorMessage = 'Server xatosi';
    }

    print('❌ Error: $errorMessage');
    handler.next(err);
  }
}
