class Sale {
  final int? id;
  final double total;
  final double profit;
  final String paymentMethod;
  final DateTime createdAt;

  Sale({
    this.id,
    required this.total,
    required this.profit,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as int?,
      total: (map['total'] as num).toDouble(),
      profit: (map['profit'] as num?)?.toDouble() ?? 0,
      paymentMethod: map['payment_method'] as String? ?? 'Cash',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'total': total,
      'profit': profit,
      'payment_method': paymentMethod,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
