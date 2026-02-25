class Property {
  final String id;
  final String name;
  final String address;
  final String city;
  final String postalCode;
  final String country;
  final PropertyType type;
  final double surface;
  final int rooms;
  final String? dpeRating;
  final double? annualEnergyConsumption;
  final DateTime createdAt;

  Property({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.country,
    required this.type,
    required this.surface,
    required this.rooms,
    this.dpeRating,
    this.annualEnergyConsumption,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'country': country,
      'type': type.toString(),
      'surface': surface,
      'rooms': rooms,
      'dpeRating': dpeRating,
      'annualEnergyConsumption': annualEnergyConsumption,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Property.fromMap(Map<String, dynamic> map) {
    return Property(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      city: map['city'],
      postalCode: map['postalCode'],
      country: map['country'],
      type: PropertyType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => PropertyType.apartment,
      ),
      surface: map['surface'],
      rooms: map['rooms'],
      dpeRating: map['dpeRating'],
      annualEnergyConsumption: map['annualEnergyConsumption'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Property copyWith({
    String? name,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    PropertyType? type,
    double? surface,
    int? rooms,
    String? dpeRating,
    double? annualEnergyConsumption,
  }) {
    return Property(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      type: type ?? this.type,
      surface: surface ?? this.surface,
      rooms: rooms ?? this.rooms,
      dpeRating: dpeRating ?? this.dpeRating,
      annualEnergyConsumption: annualEnergyConsumption ?? this.annualEnergyConsumption,
      createdAt: createdAt,
    );
  }
}

enum PropertyType {
  apartment,
  house,
  studio,
  commercial,
  parking,
  other,
}
