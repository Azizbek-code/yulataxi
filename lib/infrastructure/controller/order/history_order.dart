// controllers/order_history_controller.dart

import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
// controllers/order_history_controller.dart

class OrderHistoryController extends GetxController {
  final Dio _dio = Get.find<Dio>();
  final UserRepository _userRepository = Get.find<UserRepository>();

  final RxBool isLoading = true.obs;
  final RxList<OrderModel> orderHistory = <OrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrderHistory();
  }

  Future<void> fetchOrderHistory() async {
    try {
      isLoading(true);
      orderHistory.clear();

      final token = await _userRepository.secureStorage.read('access_token');
      if (token == null) {
        Get.snackbar("Xatolik", "Siz tizimga kirmagansiz. yoki token yo'q");
        isLoading(false);
        return;
      }

      final response = await _dio.get(
        AppAndpoint.orderHistory,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final historyResponse = OrderHistoryResponse.fromJson(response.data);
        orderHistory.assignAll(historyResponse.data);
        log("✅ ${historyResponse.data.length} ta buyurtma topildi.");

        // ✅ YANGI: Manzil nomlarini yuklashni boshlash
        for (var order in orderHistory) {
          _loadOrderAddresses(order);
        }
      } else {
        Get.snackbar("Xatolik", "Ma'lumotlarni yuklab bo'lmadi.");
      }
    } on DioException catch (e) {
      log("❌ Buyurtmalar tarixini olishda xato: ${e.response?.data}");
      _addMockOrders();
    } catch (e, s) {
      log("❌ Noma'lum xato: $s");
      log("❌ Noma'lum xato: $e");
      _addMockOrders();
    } finally {
      isLoading(false);
    }
  }

  void _addMockOrders() {
    log("📝 Mock buyurtmalar qo'shilmoqda...");
    final now = DateTime.now();
    final mockPayment = PaymentModel(
      id: "p1",
      orderId: "mock_1",
      amount: "15000",
      method: "cash",
      status: "paid",
      paidAt: now,
      createdAt: now,
      updatedAt: now,
      active: true,
    );

    orderHistory.assignAll([
      OrderModel(
        id: "mock_1",
        userId: "mock_user_123",
        price: "15000",
        status: "finished",
        startLat: "41.2995",
        startLng: "69.2401",
        endLat: "41.3111",
        endLng: "69.2797",
        distanceKm: "5.2",
        durationMin: "12",
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        taxiCategoryId: "standard",
        payment: mockPayment,
      ),
      OrderModel(
        id: "mock_2",
        userId: "mock_user_123",
        price: "22000",
        status: "finished",
        startLat: "41.3111",
        startLng: "69.2797",
        endLat: "41.2827",
        endLng: "69.2155",
        distanceKm: "8.5",
        durationMin: "20",
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
        taxiCategoryId: "comfort",
        payment: mockPayment,
      ),
      OrderModel(
        id: "mock_3",
        userId: "mock_user_123",
        price: "12000",
        status: "canceled",
        startLat: "41.2827",
        startLng: "69.2155",
        endLat: "41.2995",
        endLng: "69.2401",
        distanceKm: "4.1",
        durationMin: "10",
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 5)),
        taxiCategoryId: "standard",
        payment: mockPayment,
      ),
    ]);
    
    for (var order in orderHistory) {
      _loadOrderAddresses(order);
    }
  }

  /// ✅ Koordinatalardan manzil nomini yuklash va modelni yangilash
  Future<void> _loadOrderAddresses(OrderModel order) async {
    try {
      // 1. Qayerdan (Start Address)
      String startAddress = await _getAddressFromCoordinates(
        double.tryParse(order.startLat) ?? 0.0,
        double.tryParse(order.startLng) ?? 0.0,
      );
      order.startAddress.value = startAddress; // OrderModel ichidagi RxString

      // 2. Qayerga (End Address)
      String endAddress = await _getAddressFromCoordinates(
        double.tryParse(order.endLat) ?? 0.0,
        double.tryParse(order.endLng) ?? 0.0,
      );
      order.endAddress.value = endAddress;
    } catch (e) {
      log("Geocoding'da xato yuz berdi: $e");
      order.startAddress.value = 'Manzilni yuklashda xato';
      order.endAddress.value = 'Manzilni yuklashda xato';
    }
  }

  Future<String> _getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    if (latitude == 0.0 && longitude == 0.0) return 'Manzil noma\'lum';

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return [
          place.street,
          place.name,
          place.subLocality,
        ].where((e) => e != null && e.isNotEmpty).join(', ');
      }
      return 'Manzil topilmadi';
    } catch (e) {
      return '';
    }
  }

  // --- Statusni Tarjima qilish Metodi ---
  String translateStatus(String status) {
    switch (status) {
      case 'pending':
        return 'Kutilmoqda';
      case 'accepted':
        return 'Qabul qilingan';
      case 'on_the_way':
        return 'Yo\'lda';
      case 'finished':
        return 'Yakunlangan';
      case 'canceled':
        return 'Bekor qilingan';
      default:
        return status.capitalizeFirst ?? status;
    }
  }
}
