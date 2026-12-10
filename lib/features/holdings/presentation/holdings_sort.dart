import 'package:demo_trading/features/trading/domain/entities/holding.dart';

enum HoldingsSortKey {
  pnl('P&L'),
  value('Value'),
  symbol('Symbol');

  const HoldingsSortKey(this.label);

  final String label;

  /// Direction used when the key is first selected.
  bool get defaultDescending => this != HoldingsSortKey.symbol;

  /// Whether the order can change when prices tick.
  bool get dependsOnPrice => this != HoldingsSortKey.symbol;
}

class HoldingsSort {
  const HoldingsSort({required this.key, required this.descending});

  static const initial = HoldingsSort(
    key: HoldingsSortKey.pnl,
    descending: true,
  );

  final HoldingsSortKey key;
  final bool descending;

  /// Tapping the active key flips direction; a new key uses its default.
  HoldingsSort select(HoldingsSortKey next) {
    if (next == key) {
      return HoldingsSort(key: key, descending: !descending);
    }
    return HoldingsSort(key: next, descending: next.defaultDescending);
  }
}

int holdingValuePaise(Holding holding, int ltpPaise) =>
    holding.quantity * ltpPaise;

int holdingPnlPaise(Holding holding, int ltpPaise) =>
    holdingValuePaise(holding, ltpPaise) - holding.totalInvestmentPaise;

/// Returns a new sorted list. Ties fall back to symbol so the order is stable
/// between ticks.
List<Holding> sortHoldings(
  List<Holding> holdings,
  HoldingsSort sort,
  int Function(Holding holding) ltpPaiseOf,
) {
  int metric(Holding holding) => switch (sort.key) {
    HoldingsSortKey.pnl => holdingPnlPaise(holding, ltpPaiseOf(holding)),
    HoldingsSortKey.value => holdingValuePaise(holding, ltpPaiseOf(holding)),
    HoldingsSortKey.symbol => 0,
  };

  final keyed = [for (final holding in holdings) (holding, metric(holding))];
  keyed.sort((a, b) {
    var result = sort.key == HoldingsSortKey.symbol
        ? a.$1.symbol.compareTo(b.$1.symbol)
        : a.$2.compareTo(b.$2);
    if (sort.descending) {
      result = -result;
    }
    return result != 0 ? result : a.$1.symbol.compareTo(b.$1.symbol);
  });
  return [for (final entry in keyed) entry.$1];
}
