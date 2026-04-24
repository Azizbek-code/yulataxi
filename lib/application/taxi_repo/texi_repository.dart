import 'package:yula/core/all_file_path/all_file_path.dart';
import 'dart:developer';

class TaxiRepository {
  String _orderId = "";

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppAndpoint.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  /// 🚕 Taksi kategoriyalarini olish
  Future<List<TaxiCategory>> fetchCategories(String lang) async {
    try {
      log("🔍 Taksi kategoriyalarini yuklanmoqda...");

      final response = await _dio.get(
        AppAndpoint.taxiCategories,
        queryParameters: {'language': lang},
      );

      final data = response.data['data'] as List;
      final categories = data.map((e) => TaxiCategory.fromJson(e)).toList();

      log("✅ ${categories.length} ta kategoriya yuklandi");
      return categories;
    } on DioException catch (e) {
      log("❌ Kategoriya yuklanishida xato: ${e.message}");
      rethrow;
    } catch (e) {
      log("❌ Noma'lum xato: $e");
      rethrow;
    }
  }

  /// 🆕 Order yaratish (REST API)
  Future<OrderResponse> createOrder({
    required CreateOrderRequest request,
    required String token,
  }) async {
    try {
      log("📤 Order yaratilmoqda...");
      log("📍 Start: ${request.startLat}, ${request.startLng}");
      log("📍 End: ${request.endLat}, ${request.endLng}");
      log("🚕 Taxi: ${request.taxiCategoryId}");

      final response = await _dio.post(
        AppAndpoint.taxiOrderCreate,
        data: request.toJson(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      log("✅ Order yaratildi: ${response.statusCode}");
      // log("✅ Order yaratildi: ${response}");

      final order = OrderResponse.fromJson(response.data);
      log(" Order message: ${order.message}");
      log(" id order : ${order.data.order.id}");
      _orderId = order.data.order.id;
      // log(" Order id: ${_orderId = order}");

      return order;
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data['message'] ?? 'Order yaratishda xatolik';
      final statusCode = e.response?.statusCode;

      log("❌ Order xatosi ($statusCode): $errorMessage");

      throw Exception(errorMessage);
    } catch (e) {
      log("❌ Order yaratishda noma'lum xato: $e");
      rethrow;
    }
  }

  String get orderId {
    if (_orderId.isEmpty) {
      log("cancel uchun order empty");

      return '';
    }
    log("cancel uchun order id $_orderId");
    return _orderId;
  }

  /// 🆕 Order cancel qilish (PATCH metodi bilan)
  Future<void> cancelOrder({required String token}) async {
    try {
      // ✅ Order ID tekshiruvi
      if (_orderId.isEmpty) {
        log("⚠️ Order ID bo'sh - cancel qilinmaydi");
        return;
      }

      log("❌ Order cancel qilinyapti: $_orderId");

      const endpoint = '/orders/update-status';
      final url = '$endpoint/$_orderId';
      
      log("📍 URL: $url");
      log("📦 Data: {status: cancelled}");

      final response = await _dio.patch(
        url,
        data: {
          "status": "cancelled", // ✅ 2 ta "l" bilan
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      log("✅ Order cancel qilindi: $_orderId");
      log("📥 Server response: ${response.data}");
      
      // Bekor qilingandan keyin orderId'ni tozalash
      _orderId = "";
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final errorMessage = e.response?.data?['message'] ?? 
                          e.response?.data?.toString() ?? 
                          e.message;

      log("❌ Order cancel xatosi:");
      log("   Status: $statusCode");
      log("   Message: $errorMessage");
      log("   Response data: ${e.response?.data}");
      log("   Order ID: $_orderId");
      
      // ⚠️ 400 xato - server validatsiyasi
      // Buni silent qilamiz chunki user allaqachon back bosganda ketayapti
      // rethrow; // Xatoni qayta throw qilmaymiz
    } catch (e) {
      log("❌ Order cancel qilishda noma'lum xato: $e");
      // rethrow; // Xatoni qayta throw qilmaymiz
    }
  }

  /// 🚗 Nearby drivers olish
  Future<List<Map<String, dynamic>>> fetchNearbyDrivers({
    required double lat,
    required double lng,
    required String token,
  }) async {
    try {
      log("🔍 Nearby drivers yuklanmoqda...");

      final response = await _dio.get(
        AppAndpoint.nearbyDrivers,
        queryParameters: {
          'lat': lat,
          'lng': lng,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data['data'] as List;
      final drivers = data.map((e) => e as Map<String, dynamic>).toList();

      log("✅ ${drivers.length} ta driver topildi");
      return drivers;
    } on DioException catch (e) {
      log("❌ Nearby drivers yuklanishida xato: ${e.message}");
      rethrow;
    } catch (e) {
      log("❌ Noma'lum xato: $e");
      rethrow;
    }
  }
}
