import 'dart:io';

class UserEditModel {
  final String name;
  final String email;
  final String? password;
  final File? photo;
  final String? photoUrl;

  UserEditModel({
    required this.name,
    required this.email,
    this.password,
    this.photo,
    this.photoUrl,
  });

  Map<String, dynamic> toFormDataMap() {
    final map = {'name': name, 'email': email};

    if (password != null && password!.isNotEmpty) {
      map['password'] = password!;
    }

    return map;
  }
}
