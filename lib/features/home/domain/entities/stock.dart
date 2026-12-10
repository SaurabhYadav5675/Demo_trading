import 'package:demo_trading/core/utils/money.dart';

/// A row from the `stocks` table. Live price comes from `MarketFeed`.
class Stock {
  const Stock({
    required this.id,
    required this.symbol,
    required this.name,
    required this.openingPrice,
  });

  final int id;
  final String symbol;
  final String name;
  final Money openingPrice;
}
