import 'dart:developer';
import 'dart:io';
import 'package:yula/core/all_file_path/all_file_path.dart';

class ChatService {
  final Dio dio;
  final SecureStorageService storage;

  ChatService({required this.dio, required this.storage});

  /// 📡 Chatlar ro'yxatini olish
  Future<ChatListResponse> getChatList({
    required String language,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      log('📡 Fetching chat list: page=$page, limit=$limit, lang=$language');

      // Token olish
      final token = await storage.read('access_token');
      if (token == null || token.isEmpty) {
        throw Exception('Token topilmadi. Iltimos, qayta kiring.');
      }

      // Request
      final response = await dio.get(
        '/chat/list',
        queryParameters: {'language': language, 'page': page, 'limit': limit},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log('✅ Chat list response: ${response.statusCode}');
      log('✅ Chat list response: $response');

      if (response.statusCode == 200) {
        return ChatListResponse.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Chatlar yuklanmadi: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio error: ${e.message}');
      log('   Type: ${e.type}');
      log('   Response: ${e.response?.data}');
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      log('❌ Unexpected error: $e');
      log('   Stack: $stackTrace');
      rethrow;
    }
  }

  /// 💬 Text message yuborish
  Future<void> sendMessage({
    required String chatId,
    required String message,
    required String messageType,
  }) async {
    try {
      log('📤 Sending message to chat: $chatId');

      final token = await storage.read('access_token');
      if (token == null || token.isEmpty) {
        throw Exception('Token topilmadi');
      }

      final response = await dio.post(
        '/chat/$chatId/message',
        data: {'message': message, 'message_type': messageType},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log('✅ Message sent: ${response.statusCode}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Xabar yuborilmadi: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Send message error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  /// 🖼️ Image yuborish
  Future<String> sendImage({
    required String chatId,
    required File imageFile,
  }) async {
    try {
      log('📤 Sending image to chat: $chatId');

      final token = await storage.read('access_token');
      if (token == null || token.isEmpty) {
        throw Exception('Token topilmadi');
      }

      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'chat_image.jpg',
        ),
        'message_type': 'image',
      });

      final response = await dio.post(
        '/chat/$chatId/message',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log('✅ Image sent: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['data']?['image_url'] as String? ?? '';
      } else {
        throw Exception('Rasm yuborilmadi: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Send image error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  /// 📥 Chat messages'larni olish
  Future<List<MessageModel>> getMessages(String chatId) async {
    try {
      log('📥 Fetching messages for chat: $chatId');

      final token = await storage.read('access_token');
      if (token == null || token.isEmpty) {
        throw Exception('Token topilmadi');
      }

      final response = await dio.get(
        '/chat/$chatId/messages',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log('✅ Messages response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> messagesJson = response.data['messages'] as List;
        return messagesJson
            .map(
              (json) => MessageModel(
                id: json['id'] as String,
                message: json['message'] as String? ?? '',
                messageType: json['message_type'] as String? ?? 'text',
                imageUrl: json['image_url'] as String?,
                isSentByUser: json['is_sent_by_user'] as bool? ?? false,
                createdAt:
                    DateTime.tryParse(json['created_at'] as String? ?? '') ??
                    DateTime.now(),
              ),
            )
            .toList();
      } else {
        throw Exception('Xabarlar yuklanmadi: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Get messages error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  /// ⚠️ Dio error handling
  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Ulanish vaqti tugadi');
      case DioExceptionType.sendTimeout:
        return Exception('Yuborish vaqti tugadi');
      case DioExceptionType.receiveTimeout:
        return Exception('Qabul qilish vaqti tugadi');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Server xatosi';
        return Exception('[$statusCode] $message');
      case DioExceptionType.cancel:
        return Exception('So\'rov bekor qilindi');
      case DioExceptionType.connectionError:
        return Exception('Internet ulanishi yo\'q');
      default:
        return Exception('Noma\'lum xato: ${e.message}');
    }
  }
}
/*
class ChatService {
  final Dio dio;
  final SecureStorageService storage;

  ChatService({required this.dio, required this.storage});

  ///  Chatlar ro'yxatini olish
  Future<ChatListResponse> getChatList({
    required String language,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      log('📡 Fetching chat list: page=$page, limit=$limit, lang=$language');

      // Token olish
      final token = await storage.read('access_token');
      if (token == null || token.isEmpty) {
        throw Exception('Token topilmadi. Iltimos, qayta kiring.');
      }

      // Request
      final response = await dio.get(
        AppAndpoint.chatList,
        queryParameters: {'language': language, 'page': page, 'limit': limit},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      log('✅ Chat list response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return ChatListResponse.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Chatlar yuklanmadi: ${response.statusCode}');
      }
    } on DioException catch (e) {
      log('❌ Dio error: ${e.message}');
      log('   Type: ${e.type}');
      log('   Response: ${e.response?.data}');
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      log('❌ Unexpected error: $e');
      log('   Stack: $stackTrace');
      rethrow;
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Ulanish vaqti tugadi');
      case DioExceptionType.sendTimeout:
        return Exception('Yuborish vaqti tugadi');
      case DioExceptionType.receiveTimeout:
        return Exception('Qabul qilish vaqti tugadi');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Server xatosi';
        return Exception('[$statusCode] $message');
      case DioExceptionType.cancel:
        return Exception('So\'rov bekor qilindi');
      case DioExceptionType.connectionError:
        return Exception('Internet ulanishi yo\'q');
      default:
        return Exception('Noma\'lum xato: ${e.message}');
    }
  }
}
*/