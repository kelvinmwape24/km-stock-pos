import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/sales_history_datasource.dart';
import '../../domain/entities/sale.dart';

final salesDatasourceProvider = Provider((ref) => SalesHistoryDatasource());

final salesListProvider = FutureProvider<List<Sale>>((ref) async {
  return ref.read(salesDatasourceProvider).getAll();
});

final todayStatsProvider = FutureProvider<Map<String, double>>((ref) async {
  return ref.read(salesDatasourceProvider).getTodayStats();
});
