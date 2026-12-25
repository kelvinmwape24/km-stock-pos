class Sale {
  final int? id;
  final double total;
  final double profit;
  final String paymentMethod;
  final DateTime createdAt;
  Sale({this.id, required this.total, required this.profit, required this.paymentMethod, required this.createdAt});
}
