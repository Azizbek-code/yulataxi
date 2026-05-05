import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

class TaxiCategory {
  final String id;
  final String name;
  final String? iconUrl;
  final double price;

  TaxiCategory({
    required this.id,
    required this.name,
    this.iconUrl,
    required this.price,
  });

  factory TaxiCategory.fromJson(Map<String, dynamic> json, String lang) {
    return TaxiCategory(
      id: json['id'],
      name: json['name_$lang'] ?? json['name_uz'] ?? '',
      iconUrl: json['icon_url'],
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
    );
  }
}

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
        .where((c) => c['is_active'] == true)
        .map((c) => TaxiCategory.fromJson(c, lang))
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
    return res.data['data'];
  }
}
