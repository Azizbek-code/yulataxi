import '../user/user_response_model.dart';

class LoginWithPhoneResponseModel {
  final UserModel user;
  final String accessToken;
  final String refreshToken;

  const LoginWithPhoneResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory LoginWithPhoneResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginWithPhoneResponseModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: (json['accessToken'] ?? json['access_token']) as String? ?? '',
      refreshToken: (json['refreshToken'] ?? json['refresh_token']) as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'accessToken': accessToken,
    'refreshToken': refreshToken,
  };
}
