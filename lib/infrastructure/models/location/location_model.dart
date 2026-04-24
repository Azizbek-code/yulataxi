class LocationModel {
  final double lat;
  final double lng;
  final double? accuracy;
  final double? speed;
  final double? bearing;
  final String? orderId;
  final String? userId;
  final String? driverId;

  const LocationModel({
    required this.lat,
    required this.lng,
    this.accuracy,
    this.speed,
    this.bearing,
    this.orderId,
    this.userId,
    this.driverId,
  });

  Map<String, dynamic> toJson() => {
    "user_id": userId,
    "order_id": orderId,
    "lat": lat,
    "lng": lng,
    "accuracy": accuracy,
  };

  Map<String, dynamic> toJsonDriver() => {
    "driver_id": driverId,
    "order_id": orderId,
    "lat": lat,
    "lng": lng,
    "speed": speed,
    "bearing": bearing,
  };

  @override
  String toString() {
    return 'LocationModel(lat: $lat, lng: $lng, accuracy: $accuracy, speed: $speed, bearing: $bearing, orderId: $orderId, userId: $userId, driverId: $driverId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is LocationModel &&
        other.lat == lat &&
        other.lng == lng &&
        other.accuracy == accuracy &&
        other.speed == speed &&
        other.bearing == bearing &&
        other.orderId == orderId &&
        other.userId == userId &&
        other.driverId == driverId;
  }

  @override
  int get hashCode {
    return lat.hashCode ^
        lng.hashCode ^
        accuracy.hashCode ^
        speed.hashCode ^
        bearing.hashCode ^
        orderId.hashCode ^
        userId.hashCode ^
        driverId.hashCode;
  }
}
