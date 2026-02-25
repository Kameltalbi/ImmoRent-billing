import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/property.dart';
import '../models/tenant.dart';
import '../models/payment.dart';
import '../models/expense.dart';
import '../models/energy_consumption.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('immorent.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const textTypeNullable = 'TEXT';
    const realTypeNullable = 'REAL';

    await db.execute('''
      CREATE TABLE properties (
        id $idType,
        name $textType,
        address $textType,
        city $textType,
        postalCode $textType,
        country $textType,
        type $textType,
        surface $realType,
        rooms $intType,
        dpeRating $textTypeNullable,
        annualEnergyConsumption $realTypeNullable,
        createdAt $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE tenants (
        id $idType,
        propertyId $textType,
        firstName $textType,
        lastName $textType,
        email $textType,
        phone $textTypeNullable,
        monthlyRent $realType,
        charges $realTypeNullable,
        leaseStartDate $textType,
        leaseEndDate $textTypeNullable,
        paymentDay $intType,
        deposit $realTypeNullable,
        isActive $intType,
        createdAt $textType,
        FOREIGN KEY (propertyId) REFERENCES properties (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id $idType,
        tenantId $textType,
        propertyId $textType,
        dueDate $textType,
        paidDate $textTypeNullable,
        amount $realType,
        chargesAmount $realTypeNullable,
        status $textType,
        method $textTypeNullable,
        reference $textTypeNullable,
        notes $textTypeNullable,
        createdAt $textType,
        FOREIGN KEY (tenantId) REFERENCES tenants (id),
        FOREIGN KEY (propertyId) REFERENCES properties (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id $idType,
        propertyId $textType,
        description $textType,
        amount $realType,
        category $textType,
        date $textType,
        invoiceNumber $textTypeNullable,
        supplier $textTypeNullable,
        documentPath $textTypeNullable,
        isDeductible $intType,
        chargeableToTenant $intType,
        notes $textTypeNullable,
        createdAt $textType,
        FOREIGN KEY (propertyId) REFERENCES properties (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE energy_consumptions (
        id $idType,
        propertyId $textType,
        type $textType,
        consumption $realType,
        unit $textType,
        periodStart $textType,
        periodEnd $textType,
        cost $realTypeNullable,
        carbonEmission $realTypeNullable,
        createdAt $textType,
        FOREIGN KEY (propertyId) REFERENCES properties (id)
      )
    ''');
  }

  Future<void> insertProperty(Property property) async {
    final db = await instance.database;
    await db.insert('properties', property.toMap());
  }

  Future<List<Property>> getAllProperties() async {
    final db = await instance.database;
    final result = await db.query('properties', orderBy: 'createdAt DESC');
    return result.map((map) => Property.fromMap(map)).toList();
  }

  Future<Property?> getProperty(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'properties',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Property.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateProperty(Property property) async {
    final db = await instance.database;
    await db.update(
      'properties',
      property.toMap(),
      where: 'id = ?',
      whereArgs: [property.id],
    );
  }

  Future<void> deleteProperty(String id) async {
    final db = await instance.database;
    await db.delete(
      'properties',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertTenant(Tenant tenant) async {
    final db = await instance.database;
    await db.insert('tenants', tenant.toMap());
  }

  Future<List<Tenant>> getAllTenants() async {
    final db = await instance.database;
    final result = await db.query('tenants', orderBy: 'createdAt DESC');
    return result.map((map) => Tenant.fromMap(map)).toList();
  }

  Future<List<Tenant>> getTenantsByProperty(String propertyId) async {
    final db = await instance.database;
    final result = await db.query(
      'tenants',
      where: 'propertyId = ?',
      whereArgs: [propertyId],
      orderBy: 'isActive DESC, createdAt DESC',
    );
    return result.map((map) => Tenant.fromMap(map)).toList();
  }

  Future<Tenant?> getTenant(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'tenants',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Tenant.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateTenant(Tenant tenant) async {
    final db = await instance.database;
    await db.update(
      'tenants',
      tenant.toMap(),
      where: 'id = ?',
      whereArgs: [tenant.id],
    );
  }

  Future<void> deleteTenant(String id) async {
    final db = await instance.database;
    await db.delete(
      'tenants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertPayment(Payment payment) async {
    final db = await instance.database;
    await db.insert('payments', payment.toMap());
  }

  Future<List<Payment>> getAllPayments() async {
    final db = await instance.database;
    final result = await db.query('payments', orderBy: 'dueDate DESC');
    return result.map((map) => Payment.fromMap(map)).toList();
  }

  Future<List<Payment>> getPaymentsByTenant(String tenantId) async {
    final db = await instance.database;
    final result = await db.query(
      'payments',
      where: 'tenantId = ?',
      whereArgs: [tenantId],
      orderBy: 'dueDate DESC',
    );
    return result.map((map) => Payment.fromMap(map)).toList();
  }

  Future<List<Payment>> getPaymentsByProperty(String propertyId) async {
    final db = await instance.database;
    final result = await db.query(
      'payments',
      where: 'propertyId = ?',
      whereArgs: [propertyId],
      orderBy: 'dueDate DESC',
    );
    return result.map((map) => Payment.fromMap(map)).toList();
  }

  Future<void> updatePayment(Payment payment) async {
    final db = await instance.database;
    await db.update(
      'payments',
      payment.toMap(),
      where: 'id = ?',
      whereArgs: [payment.id],
    );
  }

  Future<void> deletePayment(String id) async {
    final db = await instance.database;
    await db.delete(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertExpense(Expense expense) async {
    final db = await instance.database;
    await db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await instance.database;
    final result = await db.query('expenses', orderBy: 'date DESC');
    return result.map((map) => Expense.fromMap(map)).toList();
  }

  Future<List<Expense>> getExpensesByProperty(String propertyId) async {
    final db = await instance.database;
    final result = await db.query(
      'expenses',
      where: 'propertyId = ?',
      whereArgs: [propertyId],
      orderBy: 'date DESC',
    );
    return result.map((map) => Expense.fromMap(map)).toList();
  }

  Future<void> updateExpense(Expense expense) async {
    final db = await instance.database;
    await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> deleteExpense(String id) async {
    final db = await instance.database;
    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertEnergyConsumption(EnergyConsumption consumption) async {
    final db = await instance.database;
    await db.insert('energy_consumptions', consumption.toMap());
  }

  Future<List<EnergyConsumption>> getEnergyConsumptionsByProperty(String propertyId) async {
    final db = await instance.database;
    final result = await db.query(
      'energy_consumptions',
      where: 'propertyId = ?',
      whereArgs: [propertyId],
      orderBy: 'periodStart DESC',
    );
    return result.map((map) => EnergyConsumption.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
