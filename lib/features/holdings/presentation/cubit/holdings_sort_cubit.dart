import 'dart:async';

import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/features/holdings/presentation/holdings_sort.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HoldingsSortState {
  const HoldingsSortState({required this.sort, required this.holdings});

  final HoldingsSort sort;

  /// Holdings in display order.
  final List<Holding> holdings;
}

/// Owns the holdings display order. Listens only to quotes of held symbols
/// and emits only when the order actually changes, so rows (which update
/// their own P&L from their quote) are not rebuilt on every tick.
class HoldingsSortCubit extends Cubit<HoldingsSortState> {
  HoldingsSortCubit({
    required TradingCubit trading,
    required MarketFeed feed,
    required StockCatalog catalog,
  }) : _feed = feed,
       _catalog = catalog,
       super(
         const HoldingsSortState(sort: HoldingsSort.initial, holdings: []),
       ) {
    _source = trading.state.holdings;
    _rebind();
    _emitSorted(force: true);
    _subscription = trading.stream.listen(_onTrading);
  }

  final MarketFeed _feed;
  final StockCatalog _catalog;
  late final StreamSubscription<TradingState> _subscription;
  List<Holding> _source = const [];
  final List<ValueNotifier<Quote>> _bound = [];

  void select(HoldingsSortKey key) {
    final next = state.sort.select(key);
    final hadPriceKey = state.sort.key.dependsOnPrice;
    emit(
      HoldingsSortState(
        sort: next,
        holdings: sortHoldings(_source, next, _ltpPaiseOf),
      ),
    );
    if (hadPriceKey != next.key.dependsOnPrice) {
      _rebind();
    }
  }

  void _onTrading(TradingState trading) {
    if (identical(trading.holdings, _source)) {
      return;
    }
    _source = trading.holdings;
    _rebind();
    _emitSorted(force: true);
  }

  void _onTick() => _emitSorted(force: false);

  void _emitSorted({required bool force}) {
    final sorted = sortHoldings(_source, state.sort, _ltpPaiseOf);
    if (!force && _sameOrder(sorted, state.holdings)) {
      return;
    }
    emit(HoldingsSortState(sort: state.sort, holdings: sorted));
  }

  /// Subscribes to held symbols only, and only for price-based sorts.
  void _rebind() {
    for (final notifier in _bound) {
      notifier.removeListener(_onTick);
    }
    _bound.clear();
    if (!state.sort.key.dependsOnPrice) {
      return;
    }
    for (final holding in _source) {
      final notifier = _feed.quoteOf(holding.symbol);
      if (notifier != null) {
        notifier.addListener(_onTick);
        _bound.add(notifier);
      }
    }
  }

  int _ltpPaiseOf(Holding holding) =>
      _feed.quoteOf(holding.symbol)?.value.ltp.paise ??
      _catalog.find(holding.symbol)?.ltpPaise ??
      holding.avgPaise;

  bool _sameOrder(List<Holding> a, List<Holding> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i].symbol != b[i].symbol) {
        return false;
      }
    }
    return true;
  }

  @override
  Future<void> close() async {
    for (final notifier in _bound) {
      notifier.removeListener(_onTick);
    }
    _bound.clear();
    await _subscription.cancel();
    return super.close();
  }
}
