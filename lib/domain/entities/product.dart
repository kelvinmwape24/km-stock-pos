class Product {
  final int? id;
  final String name;
  final double buyingPrice;
  final double sellingPrice;
  final int quantity;
  final int lowStockLevel;

  Product({
    this.id,
    required this.name,
    required this.buyingPrice,
    required this.sellingPrice,
    required this.quantity,
    required this.lowStockLevel,
  });

  // Profit per unit
  double get profitPerUnit => sellingPrice - buyingPrice;
  // Is stock low?
  bool get isLowStock => quantity <= lowStockLevel;

  Product copyWith({
    int? id,
    String? name,
    double? buyingPrice,
    double? sellingPrice,
    int? quantity,
    int? lowStockLevel,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      buyingPrice: buyingPrice ?? this.buyingPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      lowStockLevel: lowStockLevel ?? this.lowStockLevel,
    );
  }
}
