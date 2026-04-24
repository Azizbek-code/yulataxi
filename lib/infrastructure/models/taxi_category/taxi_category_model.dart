import 'dart:convert';

class TaxiCategory {
  final String id;
  final String? name;
  final String iconUrl;
  final bool isActive;
  final DateTime createdAt;
  final String? price; // 🆕 qo‘shildi

  const TaxiCategory({
    required this.id,
    this.name,
    required this.iconUrl,
    required this.isActive,
    required this.createdAt,
    this.price, // 🆕
  });

  factory TaxiCategory.fromJson(Map<String, dynamic> json) {
    return TaxiCategory(
      id: json['id'] ?? '',
      name: json['name'],
      iconUrl: json['icon_url'] ?? '',
      isActive: json['is_active'] ?? false,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      price: json['price']?.toString(), // 🆕 string sifatida saqlaymiz
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_url': iconUrl,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'price': price, // 🆕
    };
  }

  TaxiCategory copyWith({
    String? id,
    String? name,
    String? iconUrl,
    bool? isActive,
    DateTime? createdAt,
    String? price, // 🆕
  }) {
    return TaxiCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      price: price ?? this.price, // 🆕
    );
  }

  @override
  String toString() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaxiCategory &&
        other.id == id &&
        other.name == name &&
        other.iconUrl == iconUrl &&
        other.isActive == isActive &&
        other.createdAt == createdAt &&
        other.price == price; // 🆕
  }

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      iconUrl.hashCode ^
      isActive.hashCode ^
      createdAt.hashCode ^
      price.hashCode; // 🆕
}
