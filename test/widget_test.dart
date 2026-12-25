import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km_stock_pos/main.dart';

void main() {
  testWidgets('KMStock POS shows splash', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KMStockApp()));
    expect(find.text('KM'), findsOneWidget);
  });
}
