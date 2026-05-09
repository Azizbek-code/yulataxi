import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../infrastructure/models/taxi_category/taxi_category_model.dart';

class PricePreview {
  final double distanceKm;
  final int estimatedMinutes;
  final double finalPrice;
  final String currency;
  final bool promoApplied;
  final Map<String, dynamic> breakdown;

  PricePreview({
    required this.distanceKm,
    required this.estimatedMinutes,
    required this.finalPrice,
    required this.currency,
    required this.promoApplied,
    required this.breakdown,
  });

  factory PricePreview.fromJson(Map<String, dynamic> json) {
    return PricePreview(
      distanceKm: (json['distanceKm'] as num).toDouble(),
      estimatedMinutes: json['estimatedMinutes'] ?? 0,
      finalPrice: (json['finalPrice'] as num).toDouble(),
      currency: json['currency'] ?? 'UZS',
      promoApplied: json['promoApplied'] ?? false,
      breakdown: json['breakdown'] ?? {},
    );
  }
}

class OrderService {
  final ApiClient _apiClient = ApiClient();

  Future<List<TaxiCategory>> getCategories({String lang = 'uz'}) async {
    final res = await _apiClient.get(Endpoints.categories);
    final List<dynamic> data = res.data;
    return data
        .map((c) => TaxiCategory.fromJson(c))
        .where((c) => c.isActive)
        .toList();
  }

  Future<PricePreview> getPricePreview({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    String? categoryId,
    String? promoCode,
  }) async {
    final res = await _apiClient.post(Endpoints.baseUrl + '/orders/price-preview', data: {
      'start_lat': startLat,
      'start_lng': startLng,
      'end_lat': endLat,
      'end_lng': endLng,
      if (categoryId != null) 'taxiCategoryId': categoryId,
      if (promoCode != null) 'promoCode': promoCode,
    });
    return PricePreview.fromJson(res.data);
  }

  Future<Map<String, dynamic>> createOrder({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    String? categoryId,
    String? promoCode,
    String paymentMethod = 'cash',
  }) async {
    final res = await _apiClient.post(Endpoints.createOrder, data: {
      'start_lat': startLat,
      'start_lng': startLng,
      'end_lat': endLat,
      'end_lng': endLng,
      if (categoryId != null) 'taxiCategoryId': categoryId,
      if (promoCode != null) 'promoCode': promoCode,
      'payment_method': paymentMethod,
    });
    return res.data['data'] ?? res.data;
  }

  Future<Map<String, dynamic>> getOrderById(String orderId) async {
    final res = await _apiClient.get(Endpoints.orderById(orderId));
    return res.data;
  }
}
