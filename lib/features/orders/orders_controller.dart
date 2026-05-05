import 'dart:developer';
import 'package:get/get.dart';
import 'order_socket_service.dart';
import 'order_service.dart';
import 'package:yula/infrastructure/models/taxi_category/taxi_category_model.dart';
import 'package:yula/core/services/secure_storage_service.dart';
import 'package:yula/infrastructure/controller/auth_controller/auth_controller.dart';

class OrdersController extends GetxController {
  final OrderService _orderService = OrderService();
  final OrderSocketService _socketService = Get.find<OrderSocketService>();
  
  var categories = <TaxiCategory>[].obs;
  var selectedCategory = Rxn<TaxiCategory>();
  var pricePreview = Rxn<PricePreview>();
  var isLoading = false.obs;
  var currentOrderId = RxnString();
  var orderStatus = 'pending'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCategories();
    _setupSocketListeners();
  }

  void _setupSocketListeners() {
    _socketService.onDriverAccepted = (driverId) {
      log("Order accepted by driver: $driverId");
      orderStatus.value = 'accepted';
    };

    _socketService.onStatusUpdated = (status) {
      log("Order status updated: $status");
      orderStatus.value = status;
    };

    _socketService.onOrderCompleted = (amount) {
      log("Order completed. Amount: $amount");
      orderStatus.value = 'completed';
      currentOrderId.value = null;
      Get.snackbar("Safar yakunlandi", "To'lov miqdori: $amount so'm");
    };
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _orderService.getCategories();
      categories.assignAll(cats);
      if (cats.isNotEmpty) selectedCategory.value = cats.first;
    } catch (e) {
      log("Load categories error: $e");
    }
  }

  Future<void> getPricePreview(double sLat, double sLng, double eLat, double eLng) async {
    if (selectedCategory.value == null) return;
    isLoading.value = true;
    try {
      final preview = await _orderService.getPricePreview(
        startLat: sLat,
        startLng: sLng,
        endLat: eLat,
        endLng: eLng,
        categoryId: selectedCategory.value!.id,
      );
      pricePreview.value = preview;
    } catch (e) {
      log("Price preview error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createOrder(double sLat, double sLng, double eLat, double eLng, String method) async {
    if (pricePreview.value == null) return;
    isLoading.value = true;
    try {
      final result = await _orderService.createOrder(
        startLat: sLat,
        startLng: sLng,
        endLat: eLat,
        endLng: eLng,
        categoryId: selectedCategory.value?.id,
        paymentMethod: method,
      );
      currentOrderId.value = result['order']['id'];
      orderStatus.value = 'pending';
      log("Order created: ${currentOrderId.value}");
    } catch (e) {
      log("Create order error: $e");
      Get.snackbar("Xato", "Buyurtma berishda xatolik yuz berdi");
    } finally {
      isLoading.value = false;
    }
  }
}
