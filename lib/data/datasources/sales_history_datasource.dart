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

  Future<Map<String, dynamic>> getReportData(DateTime start, DateTime end) async {
    final db = await AppDatabase.database;
    final s = start.toIso8601String().substring(0, 10);
    final e = end.add(const Duration(days: 1)).toIso8601String().substring(0, 10);
    final salesRows = await db.query(
      'sales',
      where: 'created_at >= ? AND created_at < ?',
      whereArgs: ['$s', '$e'],
      orderBy: 'created_at DESC',
    );
    double total = 0, profit = 0;
    final Map<String, double> byPayment = {};
    for (final r in salesRows) {
      total += (r['total'] as num).toDouble();
      profit += (r['profit'] as num).toDouble();
      final pm = r['payment_method'] as String;
      byPayment[pm] = (byPayment[pm] ?? 0) + (r['total'] as num).toDouble();
    }
    final ids = salesRows.map((r) => r['id'] as int).toList();
    final Map<String, int> top = {};
    if (ids.isNotEmpty) {
      final ph = List.filled(ids.length, '?').join(',');
      final itemRows = await db.query('sale_items', where: 'sale_id IN ($ph)', whereArgs: ids);
      for (final it in itemRows) {
        final name = (it['product_name'] ?? it['productName'] ?? 'Unknown').toString();
        top[name] = (top[name] ?? 0) + (it['quantity'] as int);
      }
    }
    final topSorted = top.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return {
      'sales': salesRows,
      'total': total,
      'profit': profit,
      'count': salesRows.length.toDouble(),
      'byPayment': byPayment,
      'top': topSorted.take(5).map((e) => {'name': e.key, 'qty': e.value}).toList(),
    };
  }
}
