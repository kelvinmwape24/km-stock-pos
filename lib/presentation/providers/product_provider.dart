import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../domain/entities/product.dart';

final productDatasourceProvider =
    Provider((ref) => ProductLocalDatasource());

final productListProvider =
    StateNotifierProvider<ProductNotifier, List<Product>>((ref) {
  return ProductNotifier(ref.read(productDatasourceProvider));
});

class ProductNotifier extends StateNotifier<List<Product>> {
  final ProductLocalDatasource _ds;
  ProductNotifier(this._ds) : super([]) {
    load();
  }

  Future<void> load() async {
    state = await _ds.getAll();
  }

  Future<void> add(Product p) async {
    await _ds.insert(p);
    await load();
  }

  Future<void> updateProduct(Product p) async {
    await _ds.update(p);
    await load();
  }

  Future<void> deleteProduct(int id) async {
    await _ds.delete(id);
    await load();
  }
}
