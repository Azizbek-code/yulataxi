import 'dart:convert';

/// 💳 Local Card Model - Secure Storage uchun
class SavedCardModel {
  final String id;
  final String cardNumber;
  final String cardholderName;
  final String expiryDate; // MM/YY formatida
  final bool isDefault;

  SavedCardModel({
    required this.id,
    required this.cardNumber,
    required this.cardholderName,
    required this.expiryDate,
    this.isDefault = false,
  });

  /// 🔒 Kartaning oxirgi 4 raqamini olish
  String get last4 => cardNumber.length >= 4
      ? cardNumber.substring(cardNumber.length - 4)
      : cardNumber;

  /// 🎭 Mask qilingan karta raqami (**** **** **** 1234)
  String get maskedCardNumber {
    if (cardNumber.length == 16) {
      return '**** **** **** ${cardNumber.substring(12)}';
    }
    return '**** $last4';
  }

  /// 📦 JSON'ga o'girish
  Map<String, dynamic> toJson() => {
        'id': id,
        'cardNumber': cardNumber,
        'cardholderName': cardholderName,
        'expiryDate': expiryDate,
        'isDefault': isDefault,
      };

  /// 🔄 JSON'dan olish
  factory SavedCardModel.fromJson(Map<String, dynamic> json) =>
      SavedCardModel(
        id: json['id'] ?? '',
        cardNumber: json['cardNumber'] ?? '',
        cardholderName: json['cardholderName'] ?? '',
        expiryDate: json['expiryDate'] ?? '',
        isDefault: json['isDefault'] ?? false,
      );

  /// 📝 String'ga o'girish
  String toJsonString() => jsonEncode(toJson());

  /// 🔄 String'dan olish
  factory SavedCardModel.fromJsonString(String jsonString) {
    try {
      return SavedCardModel.fromJson(jsonDecode(jsonString));
    } catch (e) {
      throw Exception('Invalid card JSON: $e');
    }
  }

  /// 📋 Nusxa yaratish
  SavedCardModel copyWith({
    String? id,
    String? cardNumber,
    String? cardholderName,
    String? expiryDate,
    bool? isDefault,
  }) {
    return SavedCardModel(
      id: id ?? this.id,
      cardNumber: cardNumber ?? this.cardNumber,
      cardholderName: cardholderName ?? this.cardholderName,
      expiryDate: expiryDate ?? this.expiryDate,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  String toString() =>
      'SavedCardModel(id: $id, last4: $last4, holder: $cardholderName, expiry: $expiryDate)';
}






