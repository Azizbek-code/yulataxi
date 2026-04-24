class UserEntity {
  final String id;
  final String? name;
  final String? phone;
  final String? email;
  final String? role;

  const UserEntity({
    required this.id,
    this.name,
    this.phone,
    this.email,
    this.role,
  });

  // ✅ Role checker'lar
  bool get isPassenger => role == 'passenger';
  bool get isDriver => role == 'driver';
  bool get isAdmin => role == 'admin';
}
