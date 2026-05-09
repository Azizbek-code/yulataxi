class OrderResponse {
  final bool success;
  final String message;
  final OrderData data;

  OrderResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: OrderData.fromJson(json['data'] ?? {}),
    );
  }
  @override
  String toString() {
    return "Order Response id ${data.order.id}";
  }
}

class OrderData {
  final Order order;
  final List<dynamic> drivers;
  final bool promoApplied;

  OrderData({
    required this.order,
    required this.drivers,
    required this.promoApplied,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      order: Order.fromJson(json['order'] ?? {}),
      drivers: json['drivers'] ?? [],
      promoApplied: json['promoApplied'] ?? false,
    );
  }
}

class Order {
  final String id;
  final String userId;
  final double startLat;
  final double startLng;
  final double endLat;
  final double endLng;
  final double distanceKm;
  final double durationMin;
  final double price;
  final String status;
  final String createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    required this.distanceKm,
    required this.durationMin,
    required this.price,
    required this.status,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return Order(
      id: json['id']?.toString() ?? '',
      userId: (json['user_id'] ?? json['userId'])?.toString() ?? '',
      startLat: parseDouble(json['start_lat']),
      startLng: parseDouble(json['start_lng']),
      endLat: parseDouble(json['end_lat']),
      endLng: parseDouble(json['end_lng']),
      distanceKm: parseDouble(json['distance_km']),
      durationMin: parseDouble(json['duration_min']),
      price: parseDouble(json['price']),
      status: json['status']?.toString() ?? 'pending',
      createdAt: (json['created_at'] ?? json['createdAt'])?.toString() ?? DateTime.now().toIso8601String(),
    );
  }
  @override
  String toString() {
    return "Order id order model $id";
  }
}
