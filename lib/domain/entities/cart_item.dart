import 'product.dart';

class CartItem {
  final Product product;
  final int quantity;
  CartItem({required this.product, required this.quantity});

  double get total => product.sellingPrice * quantity;
  double get profit => product.profitPerUnit * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }
}
