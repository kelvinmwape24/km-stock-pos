import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'pos_screen.dart';
import 'products_screen.dart';
import 'sales_history_screen.dart';
import '../providers/product_provider.dart';
import '../providers/sales_provider.dart';
import '../../core/services/pdf_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  final _pages = const [
    DashboardHome(),
    PosScreen(),
    ProductsScreen(),
    SalesHistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KMStock POS')),
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'Sell'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Sales'),
        ],
      ),
    );
  }
}

class DashboardHome extends ConsumerWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListProvider);
    final todayStats = ref.watch(todayStatsProvider);
    final lowStock = products.where((p) => p.isLowStock).toList();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(todayStatsProvider);
        ref.invalidate(productListProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Today', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          todayStats.when(
            data: (stats) => Row(
              children: [
                Expanded(child: _Card(title: "Today's Sales", value: 'K${stats['todaySales']}', color: Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _Card(title: "Today's Profit", value: 'K${stats['todayProfit']}', color: Colors.blue)),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _Card(title: 'Total Products', value: '${products.length}', color: Colors.orange)),
              const SizedBox(width: 12),
              Expanded(child: _Card(title: 'Low Stock', value: '${lowStock.length}', color: Colors.red)),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Low Stock Alert', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (lowStock.isEmpty)
            const Card(child: ListTile(title: Text('All stock is healthy ✅')))
          else
            ...lowStock.map((p) => Card(
              color: Colors.red[50],
              child: ListTile(
                title: Text(p.name),
                subtitle: Text('Only ${p.quantity} left (min ${p.lowStockLevel})'),
                trailing: const Icon(Icons.warning, color: Colors.red),
              ),
            )),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2024),
                lastDate: DateTime.now(),
                initialDateRange: DateTimeRange(start: DateTime.now(), end: DateTime.now()),
              );
              if (picked == null) return;
              final data = await ref.read(salesDatasourceProvider).getReportData(picked.start, picked.end);
              if (!context.mounted) return;
              showModalBottomSheet(
                context: context,
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Report: ${picked.start.toIso8601String().substring(0,10)} to ${picked.end.toIso8601String().substring(0,10)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Sales: K${(data['total'] as double).toStringAsFixed(2)} | Profit: K${(data['profit'] as double).toStringAsFixed(2)} | ${(data['count'] as double).toInt()} sales'),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: ElevatedButton.icon(onPressed: () => PdfService.shareDailyReport(data, picked.start, picked.end), icon: const Icon(Icons.share), label: const Text('Share'))),
                      const SizedBox(width: 8),
                      Expanded(child: OutlinedButton.icon(onPressed: () => PdfService.printDailyReport(data, picked.start, picked.end), icon: const Icon(Icons.print), label: const Text('Print'))),
                    ]),
                  ]),
                ),
              );
            },
            icon: const Icon(Icons.bar_chart),
            label: const Text('Daily Profit Report'),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              // Go to Sell tab - need to find DashboardScreen state
              // Simple: show hint, user taps Sell below
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tap Sell at bottom to start selling')));
            },
            icon: const Icon(Icons.point_of_sale),
            label: const Text('Start Selling'),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  const _Card({required this.title, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
