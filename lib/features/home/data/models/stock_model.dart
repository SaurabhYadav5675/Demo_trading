import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';

class StockModel {
  const StockModel({required this.symbol, required this.ltpPaise});

  final String symbol;
  final int ltpPaise;

  Stock toEntity() {
    final price = Money(ltpPaise);
    return Stock(symbol: symbol, ltp: price, previousClose: price);
  }
}
