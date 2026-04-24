import 'package:yula/core/all_file_path/all_file_path.dart';

/// !1
class UserModel extends UserEntity {
  final String? nameUz;
  final String? nameRu;
  final String? nameEn;
  final String? profilePhoto;
  final String? createdAt;
  final String? updatedAt;
  final dynamic wallet;
  final List<dynamic> cards;

  const UserModel({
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

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String?,
      nameUz: json['name_uz'] as String?, // To'g'ri kalit
      nameRu: json['name_ru'] as String?, // To'g'ri kalit
      nameEn: json['name_en'] as String?, // To'g'ri kalit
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

  static fromUserModelWithPhone(UserModelWithPhone userWithPhone) {}
}
