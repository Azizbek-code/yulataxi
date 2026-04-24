class OrderResponse {
  final String id;
  final String status;
  final double startLat;
  final double startLng;
  final double endLat;
  final double endLng;
  final String taxiCategoryId;
  final double estimatedPrice;
  final int estimatedTime; // seconds
  final String paymentMethod;
  final DateTime createdAt;

  OrderResponse({
    required this.id,
    required this.status,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    required this.taxiCategoryId,
    required this.estimatedPrice,
    required this.estimatedTime,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    // Agar response nested bo'lsa
    final data = json['data'] ?? json;

    return OrderResponse(
      id: data['id'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      startLat: (data['start_lat'] as num?)?.toDouble() ?? 0.0,
      startLng: (data['start_lng'] as num?)?.toDouble() ?? 0.0,
      endLat: (data['end_lat'] as num?)?.toDouble() ?? 0.0,
      endLng: (data['end_lng'] as num?)?.toDouble() ?? 0.0,
      taxiCategoryId: data['taxiCategoryId'] as String? ?? '',
      estimatedPrice: (data['estimatedPrice'] as num?)?.toDouble() ?? 0.0,
      estimatedTime: (data['estimatedTime'] as num?)?.toInt() ?? 0,
      paymentMethod: data['payment_method'] as String? ?? 'cash',
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  String toString() =>
      'OrderResponse(id: $id, status: $status, price: $estimatedPrice)';
}
