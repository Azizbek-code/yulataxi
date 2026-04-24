import 'package:yula/infrastructure/models/sign_in_with_phone/sign_in_with_phone_model.dart';

class UserResponse {
  final bool success;
  final String message;
  final UserData data;

  UserResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
    success: json['success'] ?? false,
    message: json['message'] ?? '',
    data: UserData.fromJson(json['data'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data.toJson(),
  };
}

class UserData {
  final UserModel user;
  final WalletModel? wallet;
  final CardModel? defaultCard;
  final StatsModel stats;

  UserData({
    required this.user,
    this.wallet,
    this.defaultCard,
    required this.stats,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    user: UserModel.fromJson(json['user'] ?? {}),
    wallet: json['wallet'] != null
        ? WalletModel.fromJson(json['wallet'])
        : null,
    defaultCard: json['default_card'] != null
        ? CardModel.fromJson(json['default_card'])
        : null,
    stats: StatsModel.fromJson(json['stats'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'wallet': wallet?.toJson(),
    'default_card': defaultCard?.toJson(),
    'stats': stats.toJson(),
  };
}

class UserModel {
  final String id;
  final String nameUz;
  final String? nameRu;
  final String? nameEn;
  final String? phone;
  final String? email;
  final String? profilePhoto;
  final String? role;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic wallet;
  final List<dynamic>? cards;

  UserModel({
    required this.id,
    required this.nameUz,
    this.nameRu,
    this.nameEn,
    this.phone,
    this.email,
    this.profilePhoto,
    this.role,
    this.createdAt,
    this.updatedAt,
    this.wallet,
    this.cards,
  });

  /// 🆕 fromJson - phone login'dan kelgan user uchun
  factory UserModel.fromJson(Map<String, dynamic> json) {
    print('📋 UserModel.fromJson: ${json.keys.toList()}');

    final roleValue = json['role'] as String?;
    print(
      '🎯 Role: $roleValue, Phone: ${json['phone']}, Email: ${json['email']}',
    );

    return UserModel(
      id: json['id'] as String? ?? '',
      nameUz: json['name_uz'] as String? ?? 'Unknown',
      nameRu: json['name_ru'] as String?,
      nameEn: json['name_en'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      role: roleValue ?? 'passenger',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      wallet: json['wallet'],
      cards: json['cards'] != null ? List<dynamic>.from(json['cards']) : [],
    );
  }

  /// 🆕 UserModelWithPhone'dan UserModel'ga convert qilish
  factory UserModel.fromUserModelWithPhone(UserModelWithPhone user) {
    return UserModel(
      id: user.id,
      nameUz: user.nameUz ?? 'Unknown',
      nameRu: user.nameRu,
      nameEn: user.nameEn,
      phone: user.phone,
      email: user.email,
      profilePhoto: user.profilePhoto,
      role: user.role ?? '',
      createdAt: user.createdAt != null
          ? DateTime.tryParse(user.createdAt!)
          : null,
      updatedAt: user.updatedAt != null
          ? DateTime.tryParse(user.updatedAt!)
          : null,
      wallet: user.wallet,
      cards: user.cards,
    );
  }

  @override
  String toString() =>
      'UserModel(id: $id, name: $nameUz, role: $role, phone: $phone, email: $email)';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name_uz': nameUz,
    'name_ru': nameRu,
    'name_en': nameEn,
    'phone': phone,
    'email': email,
    'profile_photo': profilePhoto,
    'role': role,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'wallet': wallet,
    'cards': cards,
  };

  String getDisplayName() {
    if (nameUz.isNotEmpty) return nameUz;
    if (nameRu != null && nameRu!.isNotEmpty) return nameRu!;
    if (nameEn != null && nameEn!.isNotEmpty) return nameEn!;
    return email ?? phone ?? 'Unknown';
  }

  String? getNameByLanguage(String lang) {
    switch (lang.toLowerCase()) {
      case 'uz':
        return nameUz.isNotEmpty ? nameUz : null;
      case 'ru':
        return nameRu;
      case 'en':
        return nameEn;
      default:
        return nameUz.isNotEmpty ? nameUz : null;
    }
  }

  String getFormattedCreatedAt() {
    if (createdAt == null) return '';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }

  // 🆕 Role getter'lari
  bool get isPassenger => role == 'passenger';
  bool get isDriver => role == 'driver';
  bool get isAdmin => role == 'admin';
}

class WalletModel {
  final int balance;
  final String currency;

  WalletModel({required this.balance, required this.currency});

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
    balance: json['balance'] ?? 0,
    currency: json['currency'] ?? 'UZS',
  );

  Map<String, dynamic> toJson() => {'balance': balance, 'currency': currency};
}

class CardModel {
  final String id;
  final String brand;
  final String last4;
  final String expiry;

  CardModel({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
    id: json['id'] ?? '',
    brand: json['brand'] ?? '',
    last4: json['last4'] ?? '',
    expiry: json['expiry'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'brand': brand,
    'last4': last4,
    'expiry': expiry,
  };
}

class StatsModel {
  final int totalOrders;
  final int reviewsGiven;
  final int reviewsReceived;
  final PassengerStatsModel? passenger;

  StatsModel({
    required this.totalOrders,
    required this.reviewsGiven,
    required this.reviewsReceived,
    this.passenger,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) => StatsModel(
    totalOrders: json['total_orders'] ?? 0,
    reviewsGiven: json['reviews_given'] ?? 0,
    reviewsReceived: json['reviews_received'] ?? 0,
    passenger: json['passenger'] != null
        ? PassengerStatsModel.fromJson(json['passenger'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'total_orders': totalOrders,
    'reviews_given': reviewsGiven,
    'reviews_received': reviewsReceived,
    'passenger': passenger?.toJson(),
  };
}

class PassengerStatsModel {
  final int completedRides;
  final int totalSpent;
  final double averageRatingGiven;

  PassengerStatsModel({
    required this.completedRides,
    required this.totalSpent,
    required this.averageRatingGiven,
  });

  factory PassengerStatsModel.fromJson(Map<String, dynamic> json) =>
      PassengerStatsModel(
        completedRides: json['completed_rides'] ?? 0,
        totalSpent: json['total_spent'] ?? 0,
        averageRatingGiven: (json['average_rating_given'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
    'completed_rides': completedRides,
    'total_spent': totalSpent,
    'average_rating_given': averageRatingGiven,
  };
}
