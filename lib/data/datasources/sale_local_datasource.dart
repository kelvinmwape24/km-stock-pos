import '../../core/database/app_database.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/sale.dart';

class SaleLocalDatasource {
  Future<int> checkout(List<CartItem> cart, String paymentMethod) async {
    final db = await AppDatabase.database;
    final total = cart.fold<double>(0, (s, i) => s + i.total);
    final profit = cart.fold<double>(0, (s, i) => s + i.profit);

    return db.transaction((txn) async {
      final saleId = await txn.insert('sales', {
        'total': total,
        'profit': profit,
        'payment_method': paymentMethod,
        'created_at': DateTime.now().toIso8601String(),
      });

      for (final item in cart) {
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item.product.id,
          'product_name': item.product.name,
          'quantity': item.quantity,
          'price': item.product.sellingPrice,
        });
        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity - ? WHERE id = ?',
          [item.quantity, item.product.id],
        );
      }
      return saleId;
    });
  }

  Future<List<Sale>> getAllSales() async {
    final db = await AppDatabase.database;
    final maps = await db.query('sales', orderBy: 'id DESC');
    return maps.map((m) => Sale.fromMap(m)).toList();
  }

  Future<List<Map<String, dynamic>>> getSaleItems(int saleId) async {
    final db = await AppDatabase.database;
    return await db.query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
  }

  Future<Map<String, double>> getTodayStats() async {
    final db = await AppDatabase.database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final result = await db.rawQuery(
      "SELECT SUM(total) as sales, SUM(profit) as profit FROM sales WHERE created_at LIKE ?",
      ['$today%'],
    );
    final row = result.first;
    return {
      'sales': (row['sales'] as num?)?.toDouble() ?? 0,
      'profit': (row['profit'] as num?)?.toDouble() ?? 0,
    };
  }
}
