class Expense {
  final String id;
  final String propertyId;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? invoiceNumber;
  final String? supplier;
  final String? documentPath;
  final bool isDeductible;
  final bool chargeableToTenant;
  final String? notes;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.propertyId,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    this.invoiceNumber,
    this.supplier,
    this.documentPath,
    this.isDeductible = true,
    this.chargeableToTenant = false,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'description': description,
      'amount': amount,
      'category': category.toString(),
      'date': date.toIso8601String(),
      'invoiceNumber': invoiceNumber,
      'supplier': supplier,
      'documentPath': documentPath,
      'isDeductible': isDeductible ? 1 : 0,
      'chargeableToTenant': chargeableToTenant ? 1 : 0,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      propertyId: map['propertyId'],
      description: map['description'],
      amount: map['amount'],
      category: ExpenseCategory.values.firstWhere(
        (e) => e.toString() == map['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.parse(map['date']),
      invoiceNumber: map['invoiceNumber'],
      supplier: map['supplier'],
      documentPath: map['documentPath'],
      isDeductible: map['isDeductible'] == 1,
      chargeableToTenant: map['chargeableToTenant'] == 1,
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Expense copyWith({
    String? description,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? invoiceNumber,
    String? supplier,
    String? documentPath,
    bool? isDeductible,
    bool? chargeableToTenant,
    String? notes,
  }) {
    return Expense(
      id: id,
      propertyId: propertyId,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      supplier: supplier ?? this.supplier,
      documentPath: documentPath ?? this.documentPath,
      isDeductible: isDeductible ?? this.isDeductible,
      chargeableToTenant: chargeableToTenant ?? this.chargeableToTenant,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}

enum ExpenseCategory {
  maintenance,
  repairs,
  insurance,
  propertyTax,
  utilities,
  management,
  legal,
  improvements,
  other,
}
