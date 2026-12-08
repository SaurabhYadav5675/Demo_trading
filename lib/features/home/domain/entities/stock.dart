import 'package:demo_trading/core/utils/money.dart';

class Stock {
  const Stock({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
  });

  final String symbol;
  final Money ltp;
  final Money previousClose;

  Money get change => ltp - previousClose;
}
