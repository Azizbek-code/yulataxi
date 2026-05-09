import 'dart:developer';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../services/secure_storage_service.dart';
import 'endpoints.dart';

class TokenInterceptor extends Interceptor {
  final SecureStorageService _storage;

  TokenInterceptor(this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      // Har so'rovga token qo'sh
      final token = await _storage.read('access_token');
      
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        log('⚠️ TokenInterceptor: Access token topilmadi');
      }
    } catch (e) {
      log('❌ TokenInterceptor Error: $e');
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      log('🔄 401 Error aniqlandi, token yangilashga harakat qilinmoqda...');
      
      // Access token eskirgan, yangilash kerak
      final refreshToken = await _storage.read('refresh_token');
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final refreshResponse = await Dio().post(
            '${Endpoints.baseUrl}${Endpoints.refresh}',
            data: {'refresh_token': refreshToken},
            options: Options(contentType: Headers.jsonContentType),
          );

          final data = refreshResponse.data['data'] ?? refreshResponse.data;
          final newAccessToken = data['access_token'] ?? data['accessToken'];
          final newRefreshToken = data['refresh_token'] ?? data['refreshToken'];

          if (newAccessToken != null) {
            log('✅ Token muvaffaqiyatli yangilandi');
            
            // Yangi tokenlarni saqlash
            await _storage.write('access_token', newAccessToken);
            if (newRefreshToken != null) {
              await _storage.write('refresh_token', newRefreshToken);
            }

            // Asl so'rovni qayta yuborish
            final requestOptions = err.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

            final response = await Dio().request(
              requestOptions.path,
              options: Options(
                method: requestOptions.method,
                headers: requestOptions.headers,
              ),
              data: requestOptions.data,
              queryParameters: requestOptions.queryParameters,
              cancelToken: requestOptions.cancelToken,
              onReceiveProgress: requestOptions.onReceiveProgress,
              onSendProgress: requestOptions.onSendProgress,
            );
            return handler.resolve(response);
          }
        } catch (e) {
          log('❌ Token refresh failed: $e');
          // Refresh ham failed, Logout qilish kerak bo'lishi mumkin
        }
      } else {
        log('⚠️ Refresh token topilmadi');
      }
    }
    handler.next(err);
  }
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log('🔵 REQUEST: ${options.method} ${options.path}');
    if (options.headers['Authorization'] != null) {
       log('   Auth: Bearer ${options.headers['Authorization'].toString().substring(0, math.min(20, options.headers['Authorization'].toString().length))}...');
    }
    if (options.data != null) log('   Data: ${options.data}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log('🟢 RESPONSE [${response.statusCode}]: ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log('🔴 ERROR [${err.response?.statusCode}]: ${err.message}');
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
    } else if (err.response?.statusCode == 401) {
      errorMessage = 'Sessiya muddati tugadi';
    }

    log('❌ Error: $errorMessage');
    handler.next(err);
  }
}
