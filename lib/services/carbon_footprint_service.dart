import '../models/energy_consumption.dart';
import '../models/property.dart';

class CarbonFootprintService {
  static const Map<EnergyType, double> emissionFactors = {
    EnergyType.electricity: 0.0571,
    EnergyType.gas: 0.227,
    EnergyType.water: 0.132,
    EnergyType.heating: 0.180,
    EnergyType.other: 0.100,
  };

  static double calculateCarbonEmission({
    required EnergyType type,
    required double consumption,
    String unit = 'kWh',
  }) {
    final factor = emissionFactors[type] ?? 0.100;
    
    double consumptionInKwh = consumption;
    if (unit == 'm3' && type == EnergyType.gas) {
      consumptionInKwh = consumption * 10.3;
    } else if (unit == 'm3' && type == EnergyType.water) {
      consumptionInKwh = consumption * 0.001;
    }

    return consumptionInKwh * factor;
  }

  static CarbonFootprint calculatePropertyFootprint({
    required Property property,
    required List<EnergyConsumption> consumptions,
  }) {
    final Map<EnergyType, double> emissionsByType = {};
    double totalEmissions = 0;

    for (var consumption in consumptions) {
      final emission = calculateCarbonEmission(
        type: consumption.type,
        consumption: consumption.consumption,
        unit: consumption.unit,
      );
      
      emissionsByType[consumption.type] = 
          (emissionsByType[consumption.type] ?? 0) + emission;
      totalEmissions += emission;
    }

    final annualEmissions = _calculateAnnualEmissions(consumptions, totalEmissions);
    
    final dpeRating = property.dpeRating ?? 
        CarbonFootprint.calculateDPERating(annualEmissions / property.surface);

    return CarbonFootprint(
      propertyId: property.id,
      totalAnnualEmissions: annualEmissions,
      dpeRating: dpeRating,
      emissionsByType: emissionsByType,
      calculatedAt: DateTime.now(),
    );
  }

  static double _calculateAnnualEmissions(
    List<EnergyConsumption> consumptions,
    double totalEmissions,
  ) {
    if (consumptions.isEmpty) return 0;

    final totalDays = consumptions.fold<int>(
      0,
      (sum, c) => sum + c.periodEnd.difference(c.periodStart).inDays,
    );

    if (totalDays == 0) return totalEmissions;

    return (totalEmissions / totalDays) * 365;
  }

  static String getDPELabel(String rating) {
    switch (rating) {
      case 'A':
        return 'Excellent';
      case 'B':
        return 'Très bon';
      case 'C':
        return 'Bon';
      case 'D':
        return 'Moyen';
      case 'E':
        return 'Passable';
      case 'F':
        return 'Médiocre';
      case 'G':
        return 'Très médiocre';
      default:
        return 'Non évalué';
    }
  }

  static String getDPEColor(String rating) {
    switch (rating) {
      case 'A':
        return '#00A651';
      case 'B':
        return '#50B848';
      case 'C':
        return '#C8D200';
      case 'D':
        return '#FDEE00';
      case 'E':
        return '#FECC00';
      case 'F':
        return '#F39200';
      case 'G':
        return '#ED1C24';
      default:
        return '#999999';
    }
  }

  static List<String> getRecommendations(String dpeRating, Property property) {
    final recommendations = <String>[];

    if (dpeRating == 'F' || dpeRating == 'G') {
      recommendations.add('Isolation thermique des murs et de la toiture');
      recommendations.add('Remplacement des fenêtres par du double vitrage');
      recommendations.add('Installation d\'un système de chauffage performant');
    } else if (dpeRating == 'D' || dpeRating == 'E') {
      recommendations.add('Amélioration de l\'isolation thermique');
      recommendations.add('Installation d\'un thermostat programmable');
      recommendations.add('Vérification de l\'étanchéité à l\'air');
    } else if (dpeRating == 'C') {
      recommendations.add('Installation de panneaux solaires');
      recommendations.add('Optimisation du système de ventilation');
    }

    if (property.type == PropertyType.house) {
      recommendations.add('Isolation du plancher bas');
    }

    return recommendations;
  }

  static double estimateRenovationCost(String currentRating, String targetRating) {
    final ratingValues = {
      'G': 7,
      'F': 6,
      'E': 5,
      'D': 4,
      'C': 3,
      'B': 2,
      'A': 1,
    };

    final currentValue = ratingValues[currentRating] ?? 4;
    final targetValue = ratingValues[targetRating] ?? 3;
    final improvement = currentValue - targetValue;

    if (improvement <= 0) return 0;

    return improvement * 15000.0;
  }

  static Map<String, dynamic> calculateEnergyEfficiencyScore(
    Property property,
    List<EnergyConsumption> consumptions,
  ) {
    final footprint = calculatePropertyFootprint(
      property: property,
      consumptions: consumptions,
    );

    final emissionsPerSqm = footprint.totalAnnualEmissions / property.surface;
    
    int score = 100;
    if (emissionsPerSqm > 450) {
      score = 0;
    } else if (emissionsPerSqm > 330) {
      score = 20;
    } else if (emissionsPerSqm > 230) {
      score = 40;
    } else if (emissionsPerSqm > 150) {
      score = 60;
    } else if (emissionsPerSqm > 90) {
      score = 80;
    }

    return {
      'score': score,
      'rating': footprint.dpeRating,
      'emissionsPerSqm': emissionsPerSqm,
      'totalEmissions': footprint.totalAnnualEmissions,
      'label': getDPELabel(footprint.dpeRating),
    };
  }
}
