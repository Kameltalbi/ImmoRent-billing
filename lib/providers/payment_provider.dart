import 'package:flutter/foundation.dart';
import '../models/payment.dart';
import '../services/database_service.dart';

class PaymentProvider with ChangeNotifier {
  List<Payment> _payments = [];
  bool _isLoading = false;

  List<Payment> get payments => _payments;
  bool get isLoading => _isLoading;

  List<Payment> get pendingPayments => 
      _payments.where((p) => p.status == PaymentStatus.pending).toList();

  List<Payment> get overduePayments => 
      _payments.where((p) => p.isOverdue).toList();

  List<Payment> get paidPayments => 
      _payments.where((p) => p.status == PaymentStatus.paid).toList();

  double get totalPendingAmount => 
      pendingPayments.fold(0, (sum, p) => sum + p.totalAmount);

  double get totalOverdueAmount => 
      overduePayments.fold(0, (sum, p) => sum + p.totalAmount);

  Future<void> loadPayments() async {
    _isLoading = true;
    notifyListeners();

    _payments = await DatabaseService.instance.getAllPayments();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPaymentsByTenant(String tenantId) async {
    _isLoading = true;
    notifyListeners();

    _payments = await DatabaseService.instance.getPaymentsByTenant(tenantId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPaymentsByProperty(String propertyId) async {
    _isLoading = true;
    notifyListeners();

    _payments = await DatabaseService.instance.getPaymentsByProperty(propertyId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPayment(Payment payment) async {
    await DatabaseService.instance.insertPayment(payment);
    await loadPayments();
  }

  Future<void> updatePayment(Payment payment) async {
    await DatabaseService.instance.updatePayment(payment);
    await loadPayments();
  }

  Future<void> markAsPaid(String paymentId, PaymentMethod method, {String? reference}) async {
    final payment = _payments.firstWhere((p) => p.id == paymentId);
    final updatedPayment = payment.copyWith(
      status: PaymentStatus.paid,
      paidDate: DateTime.now(),
      method: method,
      reference: reference,
    );
    await updatePayment(updatedPayment);
  }

  Future<void> deletePayment(String id) async {
    await DatabaseService.instance.deletePayment(id);
    await loadPayments();
  }

  Payment? getPaymentById(String id) {
    try {
      return _payments.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Payment> getPaymentsByTenantId(String tenantId) {
    return _payments.where((p) => p.tenantId == tenantId).toList();
  }
}
