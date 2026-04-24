import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class OrderRepository {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppAndpoint.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': '*/*', 'Content-Type': 'application/json'},
    ),
  );

  Future<void> createOrder({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    required String taxiCategoryId,
    required String paymentMethod,
    required String accessToken,
  }) async {
    try {
      log("🚕 Zakaz yuborilmoqda...");

      final response = await _dio.post(
        AppAndpoint.taxiOrderCreate,
        data: {
          "start_lat": startLat,
          "start_lng": startLng,
          "end_lat": endLat,
          "end_lng": endLng,
          "taxiCategoryId": taxiCategoryId,
          "payment_method": paymentMethod,
        },
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.statusCode == 201) {
        log("✅ Zakaz yaratildi: ${response.data}");
        Get.snackbar(" ok 200", "${response.data}");
      } else {
        log("⚠️ Xatolik: ${response.statusCode} ${response.data}");
        Get.snackbar(" bad ", "${response.data}");
      }
    } on DioException catch (e) {
      log("❌ createOrder Dio xato: ${e.response?.data ?? e.message}");
      Get.snackbar(" catch", "${e.message}");

      rethrow;
    } catch (e) {
      Get.snackbar(" catch", "$e");

      log("❌ createOrder umumiy xato: $e");
      rethrow;
    }
  }
}
