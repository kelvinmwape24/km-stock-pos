import '../../core/database/app_database.dart';
import '../../domain/entities/sale.dart';

class SalesHistoryDatasource {
  Future<List<Sale>> getAll() async {
    final db = await AppDatabase.database;
    final rows = await db.query('sales', orderBy: 'created_at DESC');
    return rows.map((r) => Sale(
      id: r['id'] as int,
      total: (r['total'] as num).toDouble(),
      profit: (r['profit'] as num).toDouble(),
      paymentMethod: r['payment_method'] as String,
      createdAt: DateTime.parse(r['created_at'] as String),
    )).toList();
  }

  Future<List<Map<String, dynamic>>> getItemsForSale(int saleId) async {
    final db = await AppDatabase.database;
    return db.query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
  }

  Future<Map<String, double>> getTodayStats() async {
    final db = await AppDatabase.database;
    final today = DateTime.now().toIso8601String().substring(0, 10); // YYYY-MM-DD
    final res = await db.rawQuery(
      "SELECT SUM(total) as total, SUM(profit) as profit, COUNT(*) as count FROM sales WHERE created_at LIKE ?",
      ['$today%'],
    );
    final row = res.first;
    return {
      'todaySales': (row['total'] as num?)?.toDouble() ?? 0,
      'todayProfit': (row['profit'] as num?)?.toDouble() ?? 0,
      'todayCount': (row['count'] as num?)?.toDouble() ?? 0,
    };
  }
}
