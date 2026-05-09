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
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      from: json['from'] != null 
          ? OrderLocation.fromJson(json['from']) 
          : OrderLocation(address: json['start_address'] ?? 'Noma\'lum'),
      to: json['to'] != null 
          ? OrderLocation.fromJson(json['to']) 
          : OrderLocation(address: json['end_address'] ?? 'Noma\'lum'),
      driver: json['driver'] != null ? Driver.fromJson(json['driver']) : null,
      price: (json['price'] as num?)?.toDouble(),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : (json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now()),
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
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }
}

class Driver {
  final String id;
  final String name;
  final String phone;
  final String carNumber;
  final String carModel;
  final String carColor;
  final double rating;

  Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.carNumber,
    required this.carModel,
    required this.carColor,
    required this.rating,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Haydovchi',
      phone: json['phone']?.toString() ?? '',
      carNumber: (json['car_number'] ?? json['carNumber'])?.toString() ?? "Noma'lum",
      carModel: (json['car_model'] ?? json['carModel'])?.toString() ?? "Taxi",
      carColor: (json['car_color'] ?? json['carColor'])?.toString() ?? "",
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
