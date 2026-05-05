import 'package:get/get.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import 'models/order_model.dart';

class OrdersController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  
  var myOrders = <Order>[].obs;
  var isLoading = false.obs;

  Future<void> fetchMyOrders({String? status}) async {
    isLoading.value = true;
    try {
      final response = await _apiClient.get(
        Endpoints.myOrders,
        queryParameters: {
          if (status != null) 'status': status,
        },
      );

      final List<dynamic> data = response.data['data'];
      myOrders.value = data.map((o) => Order.fromJson(o)).toList();
    } catch (e) {
      print('Fetch orders error: $e');
      Get.snackbar('Xato', 'Buyurtmalarni yuklashda xatolik yuz berdi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<Order?> createOrder({
    required double fromLat,
    required double fromLng,
    required String fromAddress,
    required double toLat,
    required double toLng,
    required String toAddress,
    required String categoryId,
    String? notes,
  }) async {
    try {
      final response = await _apiClient.post(
        Endpoints.createOrder,
        data: {
          'from': {
            'lat': fromLat,
            'lng': fromLng,
            'address': fromAddress,
          },
          'to': {
            'lat': toLat,
            'lng': toLng,
            'address': toAddress,
          },
          'categoryId': categoryId,
          'notes': notes,
          'paymentMethod': 'card',
        },
      );

      final order = Order.fromJson(response.data['data']);
      return order;
    } catch (e) {
      print('Create order error: $e');
      Get.snackbar('Xato', 'Buyurtma yaratishda xatolik yuz berdi');
      return null;
    }
  }
}
