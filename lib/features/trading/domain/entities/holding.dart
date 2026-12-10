import 'package:demo_trading/core/utils/money.dart';

class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.totalInvestmentPaise,
  });

  final String symbol;
  final int quantity;
  final int totalInvestmentPaise;

  int get avgPaise => Money.divideHalfUp(totalInvestmentPaise, quantity);
}
