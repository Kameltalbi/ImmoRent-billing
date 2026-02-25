class Payment {
  final String id;
  final String tenantId;
  final String propertyId;
  final DateTime dueDate;
  final DateTime? paidDate;
  final double amount;
  final double? chargesAmount;
  final PaymentStatus status;
  final PaymentMethod? method;
  final String? reference;
  final String? notes;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.dueDate,
    this.paidDate,
    required this.amount,
    this.chargesAmount,
    required this.status,
    this.method,
    this.reference,
    this.notes,
    required this.createdAt,
  });

  double get totalAmount => amount + (chargesAmount ?? 0);

  bool get isOverdue {
    if (status == PaymentStatus.paid) return false;
    return DateTime.now().isAfter(dueDate);
  }

  int get daysOverdue {
    if (!isOverdue) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tenantId': tenantId,
      'propertyId': propertyId,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'amount': amount,
      'chargesAmount': chargesAmount,
      'status': status.toString(),
      'method': method?.toString(),
      'reference': reference,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      tenantId: map['tenantId'],
      propertyId: map['propertyId'],
      dueDate: DateTime.parse(map['dueDate']),
      paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate']) : null,
      amount: map['amount'],
      chargesAmount: map['chargesAmount'],
      status: PaymentStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => PaymentStatus.pending,
      ),
      method: map['method'] != null
          ? PaymentMethod.values.firstWhere(
              (e) => e.toString() == map['method'],
              orElse: () => PaymentMethod.bankTransfer,
            )
          : null,
      reference: map['reference'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Payment copyWith({
    DateTime? paidDate,
    PaymentStatus? status,
    PaymentMethod? method,
    String? reference,
    String? notes,
  }) {
    return Payment(
      id: id,
      tenantId: tenantId,
      propertyId: propertyId,
      dueDate: dueDate,
      paidDate: paidDate ?? this.paidDate,
      amount: amount,
      chargesAmount: chargesAmount,
      status: status ?? this.status,
      method: method ?? this.method,
      reference: reference ?? this.reference,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}

enum PaymentStatus {
  pending,
  paid,
  late,
  cancelled,
}

enum PaymentMethod {
  bankTransfer,
  check,
  cash,
  card,
  other,
}
