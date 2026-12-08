class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgPaise,
  });

  final String symbol;
  final int quantity;
  final int avgPaise;

  Holding copyWith({int? quantity, int? avgPaise}) {
    return Holding(
      symbol: symbol,
      quantity: quantity ?? this.quantity,
      avgPaise: avgPaise ?? this.avgPaise,
    );
  }
}
