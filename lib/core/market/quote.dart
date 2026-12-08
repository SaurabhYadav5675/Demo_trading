import 'package:demo_trading/core/utils/money.dart';

class Quote {
  const Quote({
    required this.symbol,
    required this.name,
    required this.ltp,
    required this.previousClose,
    required this.direction,
  });

  final String symbol;
  final String name;
  final Money ltp;
  final Money previousClose;

  /// Last tick versus the previous last price: 1 up, -1 down, 0 unchanged.
  final int direction;

  Money get change => ltp - previousClose;

  Quote copyWith({Money? ltp, int? direction}) {
    return Quote(
      symbol: symbol,
      name: name,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose,
      direction: direction ?? this.direction,
    );
  }
}
