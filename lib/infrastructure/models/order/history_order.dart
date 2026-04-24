import 'dart:convert';

import 'package:get/get_rx/src/rx_types/rx_types.dart';

OrderHistoryResponse orderHistoryResponseFromJson(String str) =>
    OrderHistoryResponse.fromJson(json.decode(str));

class OrderHistoryResponse {
  final bool success;
  final String message;
  final List<OrderModel> data;

  OrderHistoryResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory OrderHistoryResponse.fromJson(Map<String, dynamic> json) =>
      OrderHistoryResponse(
        success: json["success"] as bool? ?? false,
        message: json["message"] as String? ?? '',
        // ✅ 1-Tuzatish: json["data"] ni null tekshirish
        data: List<OrderModel>.from(
          (json["data"] as List<dynamic>? ?? []).map(
            (x) => OrderModel.fromJson(x),
          ),
        ),
      );
}

class OrderModel {
  final String id;
  final String userId;
  final String? driverId;
  final String startLat;
  final String startLng;
  final String endLat;
  final String endLng;
  final String distanceKm;
  final String durationMin;
  final String price;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? finishedAt;
  final String taxiCategoryId;
  final PaymentModel payment; // PaymentModel alohida sinf bo'lishi kerak

  final RxString startAddress = '...'.obs;
  final RxString endAddress = '...'.obs;

  OrderModel({
    required this.id,
    required this.userId,
    this.driverId,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    required this.distanceKm,
    required this.durationMin,
    required this.price,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.finishedAt,
    required this.taxiCategoryId,
    required this.payment,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    String parseString(dynamic value) {
      return value?.toString() ?? '';
    }

    final jsonDriverId = json["driver_id"];

    return OrderModel(
      id: json["id"] ?? '',
      userId: json["user_id"] ?? '',

      driverId: jsonDriverId is String ? jsonDriverId : null,

      startLat: parseString(json["start_lat"]),
      startLng: parseString(json["start_lng"]),
      endLat: parseString(json["end_lat"]),
      endLng: parseString(json["end_lng"]),
      distanceKm: parseString(json["distance_km"]),
      durationMin: parseString(json["duration_min"]),
      price: parseString(json["price"]),

      status: json["status"] ?? 'unknown',
      taxiCategoryId: json["taxiCategoryId"] ?? '',

      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]),
      finishedAt: json["finished_at"] != null
          ? DateTime.parse(json["finished_at"])
          : null,

      payment: PaymentModel.fromJson(json["payment"]),
    );
  }
}

class PaymentModel {
  final String id;
  final String orderId;
  final String amount;
  final String method;
  final String status;
  final DateTime paidAt; // JSON'da mavjud
  final DateTime createdAt; // JSON'da mavjud
  final DateTime updatedAt; // JSON'da mavjud
  final bool active; // JSON'da mavjud

  PaymentModel({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.status,
    required this.paidAt,
    required this.createdAt,
    required this.updatedAt,
    required this.active,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
    id: json["id"] ?? '',
    orderId: json["order_id"] ?? '',
    amount: json["amount"] ?? '0',
    method: json["method"] ?? 'cash',
    status: json["status"] ?? 'unknown',
    active: json["active"] as bool? ?? false,

    // ✅ 4-Tuzatish: DateTime maydonlarini parselash
    paidAt: DateTime.parse(json["paid_at"]),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );
}
