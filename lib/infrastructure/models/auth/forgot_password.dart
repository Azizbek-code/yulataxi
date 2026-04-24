class ForgotPasswordResponseModel {
  final String message;
  final int statusCode;
  final String? error;

  const ForgotPasswordResponseModel({
    required this.message,
    required this.statusCode,
    this.error,
  });

  factory ForgotPasswordResponseModel.fromJson(
    Map<String, dynamic> json,
    int statusCode,
  ) {
    return ForgotPasswordResponseModel(
      message: json['message'] as String? ?? 'No message available',
      statusCode: statusCode,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'message': message,
    'statusCode': statusCode,
    if (error != null) 'error': error,
  };

  @override
  String toString() =>
      'ForgotPasswordResponseModel(message: $message, statusCode: $statusCode, error: $error)';
}

class ResetPasswordResponseModel {
  final bool success;
  final String?
  message; // Bool o'rniga String deb o'zgartirish tavsiya qilinadi
  final int? statusCode; // Qo'shimcha: status kodini saqlash uchun
  final String? error; // Qo'shimcha: xatolik uchun

  const ResetPasswordResponseModel({
    required this.success,
    this.message,
    this.statusCode,
    this.error,
  });

  factory ResetPasswordResponseModel.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponseModel(
      success: json['success'] as bool? ?? false,
      message:
          json['message']
              as String?, // Agar bool bo'lsa, `as bool?` sifatida o'zgartirish mumkin
      statusCode: json['statusCode'] as int?,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    if (message != null) 'message': message,
    if (statusCode != null) 'statusCode': statusCode,
    if (error != null) 'error': error,
  };
}
