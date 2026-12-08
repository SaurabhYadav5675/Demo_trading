import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';

class StockModel {
  const StockModel({
    required this.symbol,
    required this.ltpPaise,
    required this.name,
  });

  final String symbol;
  final String name;
  final int ltpPaise;

  Stock toEntity() {
    final price = Money(ltpPaise);
    return Stock(symbol: symbol, ltp: price, previousClose: price, name: name);
  }
}
