import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/database_service.dart';

class ExpenseProvider with ChangeNotifier {
  List<Expense> _expenses = [];
  bool _isLoading = false;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  List<Expense> get deductibleExpenses => 
      _expenses.where((e) => e.isDeductible).toList();

  List<Expense> get chargeableExpenses => 
      _expenses.where((e) => e.chargeableToTenant).toList();

  double get totalExpenses => 
      _expenses.fold(0, (sum, e) => sum + e.amount);

  double get totalDeductibleExpenses => 
      deductibleExpenses.fold(0, (sum, e) => sum + e.amount);

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    _expenses = await DatabaseService.instance.getAllExpenses();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadExpensesByProperty(String propertyId) async {
    _isLoading = true;
    notifyListeners();

    _expenses = await DatabaseService.instance.getExpensesByProperty(propertyId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await DatabaseService.instance.insertExpense(expense);
    await loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await DatabaseService.instance.updateExpense(expense);
    await loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    await DatabaseService.instance.deleteExpense(id);
    await loadExpenses();
  }

  Expense? getExpenseById(String id) {
    try {
      return _expenses.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Expense> getExpensesByPropertyId(String propertyId) {
    return _expenses.where((e) => e.propertyId == propertyId).toList();
  }

  Map<ExpenseCategory, double> getExpensesByCategory() {
    final Map<ExpenseCategory, double> categoryTotals = {};
    for (var expense in _expenses) {
      categoryTotals[expense.category] = 
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }
    return categoryTotals;
  }
}
