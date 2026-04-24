import 'package:yula/core/all_file_path/all_file_path.dart';

class LoginWithPhoneResponseModel {
  final UserModelWithPhone user;
  final String accessToken;
  final String refreshToken;

  const LoginWithPhoneResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory LoginWithPhoneResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginWithPhoneResponseModel(
      user: UserModelWithPhone.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'accessToken': accessToken,
    'refreshToken': refreshToken,
  };
}

class UserModelWithPhone extends UserEntity {
  final String? nameUz;
  final String? nameRu;
  final String? nameEn;
  final String? profilePhoto;
  final String? createdAt;
  final String? updatedAt;
  final dynamic wallet;
  final List<dynamic> cards;

  const UserModelWithPhone({
    required super.id,
    super.phone,
    super.email,
    super.role,
    this.nameUz,
    this.nameRu,
    this.nameEn,
    this.profilePhoto,
    this.createdAt,
    this.updatedAt,
    this.wallet,
    this.cards = const [],
  });

  factory UserModelWithPhone.fromJson(Map<String, dynamic> json) {
    return UserModelWithPhone(
      id: json['id'] as String? ?? '',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String?,
      nameUz: json['name_uz'] as String?,
      nameRu: json['name_ru'] as String?,
      nameEn: json['name_en'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      wallet: json['wallet'],
      cards: json['cards'] != null ? List<dynamic>.from(json['cards']) : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name_uz': nameUz,
    'name_ru': nameRu,
    'name_en': nameEn,
    'phone': phone,
    'email': email,
    'profile_photo': profilePhoto,
    'role': role,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'wallet': wallet,
    'cards': cards,
  };
}
