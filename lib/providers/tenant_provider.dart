import 'package:flutter/foundation.dart';
import '../models/tenant.dart';
import '../services/database_service.dart';

class TenantProvider with ChangeNotifier {
  List<Tenant> _tenants = [];
  bool _isLoading = false;

  List<Tenant> get tenants => _tenants;
  bool get isLoading => _isLoading;

  List<Tenant> get activeTenants => _tenants.where((t) => t.isActive).toList();

  Future<void> loadTenants() async {
    _isLoading = true;
    notifyListeners();

    _tenants = await DatabaseService.instance.getAllTenants();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTenantsByProperty(String propertyId) async {
    _isLoading = true;
    notifyListeners();

    _tenants = await DatabaseService.instance.getTenantsByProperty(propertyId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTenant(Tenant tenant) async {
    await DatabaseService.instance.insertTenant(tenant);
    await loadTenants();
  }

  Future<void> updateTenant(Tenant tenant) async {
    await DatabaseService.instance.updateTenant(tenant);
    await loadTenants();
  }

  Future<void> deleteTenant(String id) async {
    await DatabaseService.instance.deleteTenant(id);
    await loadTenants();
  }

  Tenant? getTenantById(String id) {
    try {
      return _tenants.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Tenant> getTenantsByPropertyId(String propertyId) {
    return _tenants.where((t) => t.propertyId == propertyId).toList();
  }
}
