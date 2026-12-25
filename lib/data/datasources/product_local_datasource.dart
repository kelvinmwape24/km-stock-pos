import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../../domain/entities/product.dart';

class ProductLocalDatasource {
  Future<List<Product>> getAll() async {
    final db = await AppDatabase.database;
    final rows = await db.query('products', orderBy: 'name ASC');
    return rows.map((r) => Product(
      id: r['id'] as int,
      name: r['name'] as String,
      buyingPrice: (r['buying_price'] as num).toDouble(),
      sellingPrice: (r['selling_price'] as num).toDouble(),
      quantity: r['quantity'] as int,
      lowStockLevel: r['low_stock_level'] as int,
    )).toList();
  }

  Future<int> insert(Product p) async {
    final db = await AppDatabase.database;
    return db.insert('products', {
      'name': p.name,
      'buying_price': p.buyingPrice,
      'selling_price': p.sellingPrice,
      'quantity': p.quantity,
      'low_stock_level': p.lowStockLevel,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> update(Product p) async {
    final db = await AppDatabase.database;
    return db.update(
      'products',
      {
        'name': p.name,
        'buying_price': p.buyingPrice,
        'selling_price': p.sellingPrice,
        'quantity': p.quantity,
        'low_stock_level': p.lowStockLevel,
      },
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
