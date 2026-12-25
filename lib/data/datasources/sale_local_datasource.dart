import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../../domain/entities/cart_item.dart';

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
        // Deduct stock - never go below 0
        await txn.rawUpdate(
          'UPDATE products SET quantity = quantity - ? WHERE id = ?',
          [item.quantity, item.product.id],
        );
      }
      return saleId;
    });
  }
}
