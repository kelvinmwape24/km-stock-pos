import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});
  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  String _search = '';
  String _payment = 'Cash';

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productListProvider);
    final cart = ref.watch(cartProvider);
    final cartTotal = ref.read(cartProvider.notifier).total;

    final filtered = products.where((p) =>
      p.name.toLowerCase().contains(_search.toLowerCase())).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search product to sell...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
              ? const Center(child: Text('No products. Add stock first.'))
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 1.4,
                    crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final p = filtered[i];
                    final outOfStock = p.quantity <= 0;
                    return InkWell(
                      onTap: () {
                        if (outOfStock) return;
                        ref.read(cartProvider.notifier).add(p);
                      },
                      child: Card(
                        color: outOfStock ? Colors.grey[200] : null,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(p.name, textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('K${p.sellingPrice} | Stock: ${p.quantity}'),
                              Text(outOfStock ? 'OUT OF STOCK' : 'Tap to add',
                                style: TextStyle(color: outOfStock ? Colors.red : Colors.green, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
          ),
          // Cart section
          if (cart.isNotEmpty) ...[
            const Divider(),
            SizedBox(
              height: 120,
              child: ListView.builder(
                itemCount: cart.length,
                itemBuilder: (_, i) {
                  final item = cart[i];
                  return ListTile(
                    dense: true,
                    title: Text('${item.product.name} x${item.quantity}'),
                    subtitle: Text('K${item.total}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.remove), onPressed: () =>
                          ref.read(cartProvider.notifier).changeQty(item.product.id!, -1)),
                        IconButton(icon: const Icon(Icons.add), onPressed: () =>
                          ref.read(cartProvider.notifier).changeQty(item.product.id!, 1)),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () =>
                          ref.read(cartProvider.notifier).remove(item.product.id!)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  DropdownButton<String>(
                    value: _payment,
                    items: const [
                      DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                      DropdownMenuItem(value: 'Mobile Money', child: Text('Mobile Money')),
                      DropdownMenuItem(value: 'Card', child: Text('Card')),
                    ],
                    onChanged: (v) => setState(() => _payment = v!),
                  ),
                  const Spacer(),
                  Text('Total: K$cartTotal', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      await ref.read(cartProvider.notifier).checkout(_payment);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sale completed! Stock updated.')));
                    },
                    child: const Text('CHECKOUT'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
