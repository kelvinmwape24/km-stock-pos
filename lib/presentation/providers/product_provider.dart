import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../domain/entities/product.dart';

final productDatasourceProvider =
    Provider((ref) => ProductLocalDatasource());

final productListProvider =
    NotifierProvider<ProductNotifier, List<Product>>(() {
  return ProductNotifier();
});

class ProductNotifier extends Notifier<List<Product>> {
  ProductLocalDatasource get _ds => ref.read(productDatasourceProvider);

  @override
  List<Product> build() {
    // Load async, start empty then fill
    _load();
    return [];
  }

  Future<void> _load() async {
    state = await _ds.getAll();
  }

  Future<void> load() async => _load();

  Future<void> add(Product p) async {
    await _ds.insert(p);
    await _load();
  }

  Future<void> updateProduct(Product p) async {
    await _ds.update(p);
    await _load();
  }

  Future<void> deleteProduct(int id) async {
    await _ds.delete(id);
    await _load();
  }
}
