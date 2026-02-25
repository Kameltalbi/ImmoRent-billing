import 'package:flutter/foundation.dart';
import '../models/property.dart';
import '../services/database_service.dart';

class PropertyProvider with ChangeNotifier {
  List<Property> _properties = [];
  bool _isLoading = false;

  List<Property> get properties => _properties;
  bool get isLoading => _isLoading;

  Future<void> loadProperties() async {
    _isLoading = true;
    notifyListeners();

    _properties = await DatabaseService.instance.getAllProperties();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProperty(Property property) async {
    await DatabaseService.instance.insertProperty(property);
    await loadProperties();
  }

  Future<void> updateProperty(Property property) async {
    await DatabaseService.instance.updateProperty(property);
    await loadProperties();
  }

  Future<void> deleteProperty(String id) async {
    await DatabaseService.instance.deleteProperty(id);
    await loadProperties();
  }

  Property? getPropertyById(String id) {
    try {
      return _properties.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}
