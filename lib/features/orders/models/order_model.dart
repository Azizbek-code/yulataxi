class Order {
  final String id;
  final String status;
  final OrderLocation from;
  final OrderLocation to;
  final Driver? driver;
  final double? price;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.status,
    required this.from,
    required this.to,
    this.driver,
    this.price,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      status: json['status'],
      from: OrderLocation.fromJson(json['from']),
      to: OrderLocation.fromJson(json['to']),
      driver: json['driver'] != null ? Driver.fromJson(json['driver']) : null,
      price: json['price']?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class OrderLocation {
  final String address;
  final double? lat;
  final double? lng;

  OrderLocation({required this.address, this.lat, this.lng});

  factory OrderLocation.fromJson(Map<String, dynamic> json) {
    return OrderLocation(
      address: json['address'] ?? '',
      lat: json['lat']?.toDouble(),
      lng: json['lng']?.toDouble(),
    );
  }
}

class Driver {
  final String id;
  final String name;
  final String phone;
  final String carNumber;
  final double rating;

  Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.carNumber,
    required this.rating,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      carNumber: json['carNumber'],
      rating: json['rating']?.toDouble() ?? 0.0,
    );
  }
}
