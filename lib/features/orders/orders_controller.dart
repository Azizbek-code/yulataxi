import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'order_socket_service.dart';
import 'order_service.dart';
import 'package:yula/infrastructure/models/taxi_category/taxi_category_model.dart';
import 'package:yula/core/services/secure_storage_service.dart';
import 'package:yula/infrastructure/controller/auth_controller/auth_controller.dart';
import 'package:yula/features/orders/models/order_model.dart';
import 'package:yula/core/widgets/bottom_sheets/taxi_bottom_sheet.dart';
import 'package:yula/ui/search_taxi/search_taxi.dart';
import 'package:yula/core/constants/colors/app_colors.dart';

class OrdersController extends GetxController {
  final OrderService _orderService = OrderService();
  final OrderSocketService _socketService = Get.find<OrderSocketService>();
  
  var categories = <TaxiCategory>[].obs;
  var selectedCategory = Rxn<TaxiCategory>();
  var pricePreview = Rxn<PricePreview>();
  var isLoading = false.obs;
  var currentOrderId = RxnString();
  var orderStatus = 'pending'.obs;
  var acceptedOrder = Rxn<Order>();

  @override
  void onInit() {
    super.onInit();
    _loadCategories();
    _setupSocketListeners();
  }

  void _setupSocketListeners() {
    _socketService.onDriverAccepted = (driverId) async {
      log("Order accepted by driver: $driverId");
      orderStatus.value = 'accepted';
      
      // Fetch the updated order info from API if needed or rely on socket
      // For now, let's assume we might need to fetch the full order details to get driver info
      try {
        if (currentOrderId.value != null) {
          final response = await _orderService.getOrderById(currentOrderId.value!);
          acceptedOrder.value = Order.fromJson(response['data']);
          
          // Close SearchingTaxi if open and show TaxiBottomSheet
          if (Get.isBottomSheetOpen ?? false) {
             Get.back(); // Close SearchingTaxi
          }
          
          Get.bottomSheet(
            TaxiBottomSheet(order: acceptedOrder.value!),
            isScrollControlled: true,
            backgroundColor: AppColors.transparent,
          );
        }
      } catch (e) {
        log("Error fetching accepted order details: $e");
      }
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
    if (selectedCategory.value == null) {
      Get.snackbar("Xato", "Kategoriya tanlanmagan");
      return;
    }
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
      
      final orderData = result['order'] ?? result;
      currentOrderId.value = orderData['id']?.toString();
      orderStatus.value = 'pending';
      log("Order created: ${currentOrderId.value}");

      // Show Searching UI
      final userId = await Get.find<SecureStorageService>().read('userId') ?? '';
      Get.bottomSheet(
        SearchingTaxi(
          centerWidget: Image.asset('assets/png/car_top.png'),
          orderId: currentOrderId.value!,
          userId: userId,
          driverId: '',
          isDriver: false,
        ),
        isScrollControlled: true,
        backgroundColor: AppColors.transparent,
        isDismissible: false,
        enableDrag: false,
      );
    } catch (e) {
      log("Create order error: $e");
      Get.snackbar("Xato", "Buyurtma berishda xatolik yuz berdi: $e", backgroundColor: AppColors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
