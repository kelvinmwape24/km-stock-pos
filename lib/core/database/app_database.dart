import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kmstock.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createProducts(db);
        await _createSales(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Phones already on v1 get sales tables added
        if (oldVersion < 2) {
          await _createSales(db);
        }
      },
    );
  }

  static Future<void> _createProducts(Database db) async {
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        buying_price REAL NOT NULL,
        selling_price REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 0,
        low_stock_level INTEGER NOT NULL DEFAULT 5,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createSales(Database db) async {
    await db.execute('''
      CREATE TABLE sales(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total REAL NOT NULL,
        profit REAL NOT NULL,
        payment_method TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sale_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales (id)
      )
    ''');
  }
}
