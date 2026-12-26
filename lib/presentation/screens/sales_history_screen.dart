import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sales_provider.dart';
import '../../core/services/pdf_service.dart';
import '../../domain/entities/sale.dart';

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
                    onTap: () => _showItems(context, ref, s),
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

  void _showItems(BuildContext ctx, WidgetRef ref, Sale sale) async {
    final items = await ref.read(salesDatasourceProvider).getItemsForSale(sale.id!);
    if (!ctx.mounted) return;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sale #${sale.id} — K${sale.total}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${sale.paymentMethod} | Profit K${sale.profit}'),
            const Divider(),
            ...items.map((it) => ListTile(
              dense: true,
              title: Text(it['product_name'] as String),
              trailing: Text('${it['quantity']} x K${it['price']} = K${(it['quantity'] as int) * (it['price'] as num)}'),
            )),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await PdfService.shareReceipt(sale, items);
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Share Receipt'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await PdfService.printReceipt(sale, items);
                    },
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
