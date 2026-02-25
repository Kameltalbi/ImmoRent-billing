class Tenant {
  final String id;
  final String propertyId;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final double monthlyRent;
  final double? charges;
  final DateTime leaseStartDate;
  final DateTime? leaseEndDate;
  final int paymentDay;
  final double? deposit;
  final bool isActive;
  final DateTime createdAt;

  Tenant({
    required this.id,
    required this.propertyId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.monthlyRent,
    this.charges,
    required this.leaseStartDate,
    this.leaseEndDate,
    required this.paymentDay,
    this.deposit,
    this.isActive = true,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  double get totalMonthlyAmount => monthlyRent + (charges ?? 0);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'monthlyRent': monthlyRent,
      'charges': charges,
      'leaseStartDate': leaseStartDate.toIso8601String(),
      'leaseEndDate': leaseEndDate?.toIso8601String(),
      'paymentDay': paymentDay,
      'deposit': deposit,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Tenant.fromMap(Map<String, dynamic> map) {
    return Tenant(
      id: map['id'],
      propertyId: map['propertyId'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      email: map['email'],
      phone: map['phone'],
      monthlyRent: map['monthlyRent'],
      charges: map['charges'],
      leaseStartDate: DateTime.parse(map['leaseStartDate']),
      leaseEndDate: map['leaseEndDate'] != null ? DateTime.parse(map['leaseEndDate']) : null,
      paymentDay: map['paymentDay'],
      deposit: map['deposit'],
      isActive: map['isActive'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Tenant copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    double? monthlyRent,
    double? charges,
    DateTime? leaseStartDate,
    DateTime? leaseEndDate,
    int? paymentDay,
    double? deposit,
    bool? isActive,
  }) {
    return Tenant(
      id: id,
      propertyId: propertyId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      charges: charges ?? this.charges,
      leaseStartDate: leaseStartDate ?? this.leaseStartDate,
      leaseEndDate: leaseEndDate ?? this.leaseEndDate,
      paymentDay: paymentDay ?? this.paymentDay,
      deposit: deposit ?? this.deposit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
