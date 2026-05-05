import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/features/orders/models/order_model.dart';

class DriverController extends GetxController {
  final ApiClient _apiClient = Get.find<ApiClient>();
  final SocketService _socketService = Get.find<SocketService>();
  final LocationService _locationService = Get.find<LocationService>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();

  var isOnline = false.obs;
  var activeOrder = Rxn<Order>();
  var newOrderRequest = Rxn<Order>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initDriverSocket();
  }

  void _initDriverSocket() async {
    final token = await _tokenStorage.getAccessToken();
    if (token != null) {
      _socketService.connect(token);
      
      // Yangi buyurtma kelganda (Notification o'rnida)
      _socketService.socket.on('order:new-request', (data) {
        log("🔔 Yangi buyurtma so'rovi: $data");
        newOrderRequest.value = Order.fromJson(data);
        _showNewOrderDialog(newOrderRequest.value!);
      });

      // Buyurtma bekor qilinganda
      _socketService.socket.on('order:cancelled', (data) {
        Get.snackbar("Eslatma", "Buyurtma mijoz tomonidan bekor qilindi");
        activeOrder.value = null;
        newOrderRequest.value = null;
      });
    }
  }

  void toggleOnline() async {
    isOnline.value = !isOnline.value;
    if (isOnline.value) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null) {
        // Lokatsiyani yuborishni boshlash (orderId bo'lmasa ham "idle" holatda)
        // startTracking odatda orderId so'raydi, lekin haydovchi online bo'lganda 
        // umumiy lokatsiya yuborishni ham yoqish mumkin.
        log("Haydovchi online bo'ldi");
      }
    } else {
      log("Haydovchi offline bo'ldi");
    }
  }

  Future<void> acceptOrder(String orderId) async {
    try {
      isLoading.value = true;
      final driverId = Get.find<AuthController>().currentUser.value?.id ?? '';
      
      final response = await _apiClient.post(
        Endpoints.acceptOrder(orderId, driverId),
      );

      if (response.statusCode == 200) {
        activeOrder.value = Order.fromJson(response.data['data']);
        newOrderRequest.value = null;
        
        // Tracking boshlash
        await _locationService.startTracking(
          orderId: orderId,
          driverId: driverId,
        );
        
        Get.snackbar("Muvaffaqiyatli", "Buyurtma qabul qilindi");
      }
    } catch (e) {
      log("Accept order error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _showNewOrderDialog(Order order) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Yangi Buyurtma!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Text("Qayerdan: ${order.from.address}"),
              Text("Qayerga: ${order.to.address}"),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(onPressed: () => Get.back(), child: const Text("Rad etish")),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      acceptOrder(order.id);
                    },
                    child: const Text("Qabul qilish"),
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
