import 'package:equatable/equatable.dart';

/// 🚕 Order yaratish uchun request model
class CreateOrderRequest extends Equatable {
  final String startLat;
  final String startLng;
  final String endLat;
  final String endLng;
  final String taxiCategoryId;
  final String? promoCode;
  final String paymentMethod;
  final String? cardId; // 💳 Card ID (agar card to'lov bo'lsa)

  const CreateOrderRequest({
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    required this.taxiCategoryId,
    this.promoCode,
    required this.paymentMethod,
    this.cardId,
  });

  /// ✅ JSON'ga convert qilish
  Map<String, dynamic> toJson() {
    return {
      'start_lat': startLat,
      'start_lng': startLng,
      'end_lat': endLat,
      'end_lng': endLng,
      'taxiCategoryId': taxiCategoryId,
      if (promoCode != null && promoCode!.isNotEmpty) 'promoCode': promoCode,
      'payment_method': paymentMethod,
      if (cardId != null && cardId!.isNotEmpty) 'card_id': cardId,
    };
  }

  /// ✅ JSON'dan model qilish
  factory CreateOrderRequest.fromJson(Map<String, dynamic> json) {
    return CreateOrderRequest(
      startLat: json['start_lat']?.toString() ?? '',
      startLng: json['start_lng']?.toString() ?? '',
      endLat: json['end_lat']?.toString() ?? '',
      endLng: json['end_lng']?.toString() ?? '',
      taxiCategoryId: json['taxiCategoryId']?.toString() ?? '',
      promoCode: json['promoCode']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? '',
      cardId: json['card_id']?.toString(),
    );
  }

  /// ✅ copyWith method
  CreateOrderRequest copyWith({
    String? startLat,
    String? startLng,
    String? endLat,
    String? endLng,
    String? taxiCategoryId,
    String? promoCode,
    String? paymentMethod,
    String? cardId,
  }) {
    return CreateOrderRequest(
      startLat: startLat ?? this.startLat,
      startLng: startLng ?? this.startLng,
      endLat: endLat ?? this.endLat,
      endLng: endLng ?? this.endLng,
      taxiCategoryId: taxiCategoryId ?? this.taxiCategoryId,
      promoCode: promoCode ?? this.promoCode,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cardId: cardId ?? this.cardId,
    );
  }

  @override
  String toString() {
    return 'CreateOrderRequest(start: ($startLat, $startLng), '
        'end: ($endLat, $endLng), '
        'taxiCategoryId: $taxiCategoryId, '
        'promoCode: $promoCode, '
        'payment: $paymentMethod, '
        'cardId: $cardId)';
  }

  @override
  List<Object?> get props => [
    startLat,
    startLng,
    endLat,
    endLng,
    taxiCategoryId,
    promoCode,
    paymentMethod,
    cardId,
  ];
}
