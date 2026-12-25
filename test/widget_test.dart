import 'package:flutter_test/flutter_test.dart';
import 'package:km_stock_pos/main.dart';

void main() {
  testWidgets('KMStock POS shows splash', (WidgetTester tester) async {
    await tester.pumpWidget(const KMStockApp());
    expect(find.text('KM'), findsOneWidget);
    expect(find.text('KMStock POS'), findsOneWidget);
  });
}
