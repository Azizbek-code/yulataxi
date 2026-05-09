import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart' hide Order;
import 'package:yula/features/orders/order_socket_service.dart';
import 'package:yula/features/orders/models/order_model.dart';
import 'package:yula/core/services/location_service.dart' as ls;

class DriverController extends GetxController {
  final ApiClient _apiClient = Get.find<ApiClient>();
  final OrderSocketService _socketService = Get.find<OrderSocketService>();
  final ls.LocationService _locationService = Get.find<ls.LocationService>();

  var isOnline = false.obs;
  var activeOrder = Rxn<Order>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _setupDriverListeners();
  }

  void _setupDriverListeners() {
    _socketService.onNewOrderRequest = (data) {
      if (!isOnline.value) return;
      log("🔔 New order request for driver: $data");
      _showRequestDialog(data);
    };
  }

  void toggleOnline() {
    isOnline.value = !isOnline.value;
    if (isOnline.value) {
      final userId = Get.find<AuthController>().currentUser.value?.id;
      if (userId != null) _socketService.register(userId);
    }
  }

  Future<void> updateStatus(String orderId, String status) async {
    try {
      isLoading.value = true;
      final response = await _apiClient.put(
        Endpoints.updateOrderStatus(orderId),
        data: {'status': status},
      );

      if (response.statusCode == 200) {
        if (status == 'completed' || status == 'cancelled') {
          activeOrder.value = null;
          _locationService.stopTracking();
        } else {
          // Statusni lokal yangilash
          activeOrder.value = Order.fromJson(response.data['data']);
        }
        Get.snackbar("Status", "Buyurtma holati yangilandi");
      }
    } catch (e) {
      log("Update status error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> acceptOrder(String orderId) async {
    try {
      isLoading.value = true;
      final driverId = Get.find<AuthController>().currentUser.value?.id;
      if (driverId == null) return;

      final response = await _apiClient.post(
        Endpoints.acceptOrder(orderId, driverId),
      );

      if (response.statusCode == 200) {
        activeOrder.value = Order.fromJson(response.data['data']);
        Get.snackbar("Muvaffaqiyatli", "Buyurtma qabul qilindi");

        // Lokatsiya kuzatishni boshlash
        _locationService.startTracking(
          orderId: orderId,
          driverId: driverId,
        );
      }
    } catch (e) {
      log("Accept order error: $e");
      Get.snackbar("Xatolik", "Buyurtmani qabul qilishda xatolik yuz berdi");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> finishOrder(String orderId) async {
    try {
      isLoading.value = true;
      final response = await _apiClient.post(Endpoints.completeOrder(orderId));
      if (response.statusCode == 200) {
        activeOrder.value = null;
        Get.snackbar("Muvaffaqiyatli", "Safar yakunlandi. Hisobingizga pul o'tkazildi");
      }
    } catch (e) {
      log("Finish order error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _showRequestDialog(Map<String, dynamic> data) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_taxi, size: 48, color: AppColors.green),
              const SizedBox(height: 16),
              const Text("Yangi Buyurtma!", 
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text("Narxi: ${data['price']} so'm", 
                style: const TextStyle(fontSize: 18, color: AppColors.green, fontWeight: FontWeight.w600)),
              Text("Masofa: ${data['distance_km']} km", 
                style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(onPressed: () => Get.back(), child: const Text("Rad etish")),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.green),
                      onPressed: () {
                        Get.back();
                        acceptOrder(data['order_id']);
                      },
                      child: const Text("Qabul qilish", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
