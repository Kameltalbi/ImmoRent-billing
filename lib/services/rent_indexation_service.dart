import 'dart:math';

class RentIndexationService {
  static const Map<String, Map<int, double>> irlIndices = {
    'France': {
      2024: 142.11,
      2023: 139.30,
      2022: 133.93,
      2021: 130.52,
      2020: 130.57,
      2019: 129.72,
      2018: 127.77,
    },
  };

  static double calculateIndexedRent({
    required double currentRent,
    required int referenceYear,
    required int currentYear,
    String country = 'France',
  }) {
    final indices = irlIndices[country];
    if (indices == null) {
      throw Exception('Indices non disponibles pour $country');
    }

    final referenceIndex = indices[referenceYear];
    final currentIndex = indices[currentYear];

    if (referenceIndex == null || currentIndex == null) {
      throw Exception('Indices non disponibles pour les années spécifiées');
    }

    final indexedRent = currentRent * (currentIndex / referenceIndex);
    return _roundToTwoDecimals(indexedRent);
  }

  static double calculateIndexationPercentage({
    required int referenceYear,
    required int currentYear,
    String country = 'France',
  }) {
    final indices = irlIndices[country];
    if (indices == null) {
      throw Exception('Indices non disponibles pour $country');
    }

    final referenceIndex = indices[referenceYear];
    final currentIndex = indices[currentYear];

    if (referenceIndex == null || currentIndex == null) {
      throw Exception('Indices non disponibles pour les années spécifiées');
    }

    final percentage = ((currentIndex - referenceIndex) / referenceIndex) * 100;
    return _roundToTwoDecimals(percentage);
  }

  static double getLatestIndex(String country) {
    final indices = irlIndices[country];
    if (indices == null || indices.isEmpty) {
      throw Exception('Indices non disponibles pour $country');
    }

    final latestYear = indices.keys.reduce((a, b) => a > b ? a : b);
    return indices[latestYear]!;
  }

  static int getLatestYear(String country) {
    final indices = irlIndices[country];
    if (indices == null || indices.isEmpty) {
      throw Exception('Indices non disponibles pour $country');
    }

    return indices.keys.reduce((a, b) => a > b ? a : b);
  }

  static Map<String, dynamic> calculateRentRevision({
    required double currentRent,
    required DateTime leaseStartDate,
    required DateTime revisionDate,
    String country = 'France',
  }) {
    final referenceYear = leaseStartDate.year;
    final currentYear = revisionDate.year;

    if (currentYear <= referenceYear) {
      return {
        'newRent': currentRent,
        'increase': 0.0,
        'percentage': 0.0,
        'message': 'Aucune révision nécessaire',
      };
    }

    try {
      final newRent = calculateIndexedRent(
        currentRent: currentRent,
        referenceYear: referenceYear,
        currentYear: currentYear,
        country: country,
      );

      final increase = newRent - currentRent;
      final percentage = calculateIndexationPercentage(
        referenceYear: referenceYear,
        currentYear: currentYear,
        country: country,
      );

      return {
        'newRent': newRent,
        'increase': increase,
        'percentage': percentage,
        'message': 'Révision calculée avec succès',
        'referenceIndex': irlIndices[country]![referenceYear],
        'currentIndex': irlIndices[country]![currentYear],
      };
    } catch (e) {
      return {
        'newRent': currentRent,
        'increase': 0.0,
        'percentage': 0.0,
        'message': 'Erreur: ${e.toString()}',
      };
    }
  }

  static double _roundToTwoDecimals(double value) {
    return (value * 100).round() / 100;
  }

  static bool canReviseRent(DateTime leaseStartDate, DateTime today) {
    final monthsSinceStart = _monthsBetween(leaseStartDate, today);
    return monthsSinceStart >= 12;
  }

  static DateTime getNextRevisionDate(DateTime leaseStartDate) {
    final today = DateTime.now();
    var nextRevision = DateTime(
      leaseStartDate.year + 1,
      leaseStartDate.month,
      leaseStartDate.day,
    );

    while (nextRevision.isBefore(today)) {
      nextRevision = DateTime(
        nextRevision.year + 1,
        nextRevision.month,
        nextRevision.day,
      );
    }

    return nextRevision;
  }

  static int _monthsBetween(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + to.month - from.month;
  }
}
