import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Servicio de base de datos - Maneja todas las operaciones con SQLite
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  /// Obtener instancia de BD
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inicializar base de datos
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'maison_des_parfums.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  /// Crear todas las tablas
  Future<void> _createTables(Database db, int version) async {
    // Tabla: Inventario
    await db.execute('''
      CREATE TABLE IF NOT EXISTS inventory_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        costPerUnit REAL NOT NULL,
        purchaseDate TEXT NOT NULL,
        provider TEXT,
        minimumThreshold REAL,
        category TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Tabla: Gastos
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id TEXT PRIMARY KEY,
        expenseType TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        paymentMethod TEXT,
        receipt TEXT,
        category TEXT NOT NULL,
        relatedItemId TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Tabla: Ventas
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id TEXT PRIMARY KEY,
        perfumeName TEXT NOT NULL,
        quantity REAL NOT NULL,
        salePrice REAL NOT NULL,
        totalPrice REAL NOT NULL,
        clientName TEXT,
        saleDate TEXT NOT NULL,
        isPaid INTEGER NOT NULL,
        paymentMethod TEXT,
        inventoryItemId TEXT,
        inventoryQuantityUsed REAL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Tabla: Órdenes
    await db.execute('''
      CREATE TABLE IF NOT EXISTS orders (
        id TEXT PRIMARY KEY,
        perfumeName TEXT NOT NULL,
        quantity REAL NOT NULL,
        agreedPrice REAL NOT NULL,
        clientName TEXT,
        orderDate TEXT NOT NULL,
        expectedDeliveryDate TEXT,
        status TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Tabla: Préstamos de Socios
    await db.execute('''
      CREATE TABLE IF NOT EXISTS partner_loans (
        id TEXT PRIMARY KEY,
        partnerName TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        loanDate TEXT NOT NULL,
        isReturned INTEGER NOT NULL,
        returnDate TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    print('✅ Base de datos inicializada correctamente');
  }

  /// Cerrar conexión
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
    }
  }
}
