class EnergyConsumption {
  final String id;
  final String propertyId;
  final EnergyType type;
  final double consumption;
  final String unit;
  final DateTime periodStart;
  final DateTime periodEnd;
  final double? cost;
  final double? carbonEmission;
  final DateTime createdAt;

  EnergyConsumption({
    required this.id,
    required this.propertyId,
    required this.type,
    required this.consumption,
    required this.unit,
    required this.periodStart,
    required this.periodEnd,
    this.cost,
    this.carbonEmission,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'type': type.toString(),
      'consumption': consumption,
      'unit': unit,
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd.toIso8601String(),
      'cost': cost,
      'carbonEmission': carbonEmission,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory EnergyConsumption.fromMap(Map<String, dynamic> map) {
    return EnergyConsumption(
      id: map['id'],
      propertyId: map['propertyId'],
      type: EnergyType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => EnergyType.electricity,
      ),
      consumption: map['consumption'],
      unit: map['unit'],
      periodStart: DateTime.parse(map['periodStart']),
      periodEnd: DateTime.parse(map['periodEnd']),
      cost: map['cost'],
      carbonEmission: map['carbonEmission'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

enum EnergyType {
  electricity,
  gas,
  water,
  heating,
  other,
}

class CarbonFootprint {
  final String propertyId;
  final double totalAnnualEmissions;
  final String dpeRating;
  final Map<EnergyType, double> emissionsByType;
  final DateTime calculatedAt;

  CarbonFootprint({
    required this.propertyId,
    required this.totalAnnualEmissions,
    required this.dpeRating,
    required this.emissionsByType,
    required this.calculatedAt,
  });

  static const Map<String, double> dpeThresholds = {
    'A': 50,
    'B': 90,
    'C': 150,
    'D': 230,
    'E': 330,
    'F': 450,
    'G': double.infinity,
  };

  static String calculateDPERating(double annualEmissions) {
    for (var entry in dpeThresholds.entries) {
      if (annualEmissions <= entry.value) {
        return entry.key;
      }
    }
    return 'G';
  }
}
