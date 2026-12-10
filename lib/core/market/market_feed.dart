import 'dart:async';
import 'dart:math';

import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:flutter/foundation.dart';

/// Single price source for the app. Each symbol has its own notifier.
class MarketFeed {
  MarketFeed._(this._quotes) {
    _timer = Timer.periodic(const Duration(milliseconds: 100), _tick);
  }

  factory MarketFeed.start(List<CatalogStock> stocks) {
    final quotes = <String, ValueNotifier<Quote>>{};
    for (final stock in stocks) {
      final open = Money(stock.ltpPaise);
      quotes[stock.symbol] = ValueNotifier(
        Quote(
          symbol: stock.symbol,
          name: stock.name,
          ltp: open,
          previousClose: open,
          direction: 0,
        ),
      );
    }
    return MarketFeed._(quotes);
  }

  final Map<String, ValueNotifier<Quote>> _quotes;
  final Random _random = Random();
  late final Timer _timer;
  var _cursor = 0;

  ValueNotifier<Quote>? quoteOf(String symbol) => _quotes[symbol];

  void _tick(Timer timer) {
    if (_quotes.isEmpty) {
      return;
    }
    final notifier = _quotes.values.elementAt(_cursor % _quotes.length);
    _cursor++;
    final current = notifier.value;
    final delta = _random.nextInt(21) - 10;
    final pull = (current.previousClose.paise - current.ltp.paise) ~/ 400;
    final step = delta + pull;
    if (step == 0) {
      return;
    }
    final nextPaise = max(1, current.ltp.paise + step);
    notifier.value = current.copyWith(
      ltp: Money(nextPaise),
      direction: nextPaise > current.ltp.paise ? 1 : -1,
    );
  }

  void dispose() {
    _timer.cancel();
    for (final notifier in _quotes.values) {
      notifier.dispose();
    }
  }
}
