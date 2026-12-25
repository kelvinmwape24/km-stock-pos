import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListProvider);
    return Scaffold(
      body: products.isEmpty
          ? const Center(child: Text('No products yet. Tap + to add.'))
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text(
                      'Sell K${p.sellingPrice} | Stock: ${p.quantity} | Profit K${p.profitPerUnit}'),
                  trailing: p.isLowStock
                      ? const Chip(label: Text('LOW'), backgroundColor: Colors.orange)
                      : null,
                  onTap: () => _showForm(context, ref, product: p),
                  onLongPress: () => _confirmDelete(context, ref, p),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, WidgetRef ref, Product p) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Delete ${p.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(productListProvider.notifier).deleteProduct(p.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showForm(BuildContext ctx, WidgetRef ref, {Product? product}) {
    final nameC = TextEditingController(text: product?.name ?? '');
    final buyC = TextEditingController(text: product?.buyingPrice.toString() ?? '');
    final sellC = TextEditingController(text: product?.sellingPrice.toString() ?? '');
    final qtyC = TextEditingController(text: product?.quantity.toString() ?? '0');
    final lowC = TextEditingController(text: product?.lowStockLevel.toString() ?? '5');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 16, left: 16, right: 16, top: 16),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(product == null ? 'Add Product' : 'Edit Product',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextFormField(controller: nameC, decoration: const InputDecoration(labelText: 'Product name *'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null),
              TextFormField(controller: buyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Buying price (K) *'),
                validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid number' : null),
              TextFormField(controller: sellC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Selling price (K) *'),
                validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid number' : null),
              TextFormField(controller: qtyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity')),
              TextFormField(controller: lowC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Low stock level')),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final p = Product(
                    id: product?.id,
                    name: nameC.text.trim(),
                    buyingPrice: double.parse(buyC.text),
                    sellingPrice: double.parse(sellC.text),
                    quantity: int.tryParse(qtyC.text) ?? 0,
                    lowStockLevel: int.tryParse(lowC.text) ?? 5,
                  );
                  if (product == null) {
                    ref.read(productListProvider.notifier).add(p);
                  } else {
                    ref.read(productListProvider.notifier).updateProduct(p);
                  }
                  Navigator.pop(ctx);
                },
                child: Text(product == null ? 'Save Product' : 'Update Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
