import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sales_provider.dart';

class SalesHistoryScreen extends ConsumerWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(salesListProvider);

    return Scaffold(
      body: sales.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('No sales yet. Make your first sale!'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(salesListProvider),
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final s = list[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('#${s.id}')),
                    title: Text('K${s.total} — ${s.paymentMethod}'),
                    subtitle: Text('Profit K${s.profit} • ${s.createdAt.toLocal().toString().substring(0, 16)}'),
                    trailing: const Icon(Icons.receipt_long),
                    onTap: () => _showItems(context, ref, s.id!),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showItems(BuildContext ctx, WidgetRef ref, int saleId) async {
    final items = await ref.read(salesDatasourceProvider).getItemsForSale(saleId);
    if (!ctx.mounted) return;
    showModalBottomSheet(
      context: ctx,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Sale #$saleId — Items', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...items.map((it) => ListTile(
            title: Text(it['product_name'] as String),
            trailing: Text('${it['quantity']} x K${it['price']} = K${(it['quantity'] as int) * (it['price'] as num)}'),
          )),
        ],
      ),
    );
  }
}
