import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';
import 'product_provider.dart';
import 'sales_provider.dart';
import '../../data/datasources/sale_local_datasource.dart';

final saleDatasourceProvider = Provider((ref) => SaleLocalDatasource());

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(() => CartNotifier());

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void add(Product p) {
    final index = state.indexWhere((i) => i.product.id == p.id);
    if (index >= 0) {
      if (state[index].quantity >= p.quantity) return;
      final updated = [...state];
      updated[index] = updated[index].copyWith(quantity: updated[index].quantity + 1);
      state = updated;
    } else {
      if (p.quantity <= 0) return;
      state = [...state, CartItem(product: p, quantity: 1)];
    }
  }

  void remove(int productId) {
    state = state.where((i) => i.product.id != productId).toList();
  }

  void changeQty(int productId, int delta) {
    final updated = state.map((i) {
      if (i.product.id == productId) {
        final newQty = i.quantity + delta;
        if (newQty <= 0) return null;
        if (newQty > i.product.quantity) return i;
        return i.copyWith(quantity: newQty);
      }
      return i;
    }).whereType<CartItem>().toList();
    state = updated;
  }

  void clear() => state = [];

  double get total => state.fold(0, (s, i) => s + i.total);

  Future<void> checkout(String method) async {
    if (state.isEmpty) return;
    final ds = ref.read(saleDatasourceProvider);
    await ds.checkout(state, method);
    // Refresh ALL stats - this was the bug
    ref.invalidate(productListProvider);
    ref.invalidate(salesListProvider);
    ref.invalidate(todayStatsProvider);
    clear();
  }
}
