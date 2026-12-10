import 'package:demo_trading/features/holdings/presentation/holdings_sort.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Bought at ₹100 (10000 paise) per share.
  const infy = Holding(
    symbol: 'INFY',
    quantity: 10,
    totalInvestmentPaise: 100000,
  );
  const tcs = Holding(symbol: 'TCS', quantity: 2, totalInvestmentPaise: 20000);
  const itc = Holding(symbol: 'ITC', quantity: 5, totalInvestmentPaise: 50000);
  const holdings = [infy, tcs, itc];

  List<String> order(HoldingsSort sort, Map<String, int> ltp) => [
    for (final h in sortHoldings(holdings, sort, (h) => ltp[h.symbol]!))
      h.symbol,
  ];

  test('defaults to P&L descending', () {
    expect(HoldingsSort.initial.key, HoldingsSortKey.pnl);
    expect(HoldingsSort.initial.descending, isTrue);
    // P&L: INFY +1000, TCS +400, ITC -500 (paise).
    expect(
      order(HoldingsSort.initial, {'INFY': 10100, 'TCS': 10200, 'ITC': 9900}),
      ['INFY', 'TCS', 'ITC'],
    );
  });

  test('row crossing from loss to gain moves up as price ticks', () {
    final before = {'INFY': 10100, 'TCS': 10200, 'ITC': 9900};
    expect(order(HoldingsSort.initial, before).last, 'ITC');

    // ITC rallies to ₹105: P&L +2500 now beats INFY's +1000.
    final after = {...before, 'ITC': 10500};
    expect(order(HoldingsSort.initial, after), ['ITC', 'INFY', 'TCS']);
  });

  test('sorts by current value and by symbol', () {
    final ltp = {'INFY': 10000, 'TCS': 10000, 'ITC': 10000};
    const byValue = HoldingsSort(key: HoldingsSortKey.value, descending: true);
    expect(order(byValue, ltp), ['INFY', 'ITC', 'TCS']);

    const bySymbol = HoldingsSort(
      key: HoldingsSortKey.symbol,
      descending: false,
    );
    expect(order(bySymbol, ltp), ['INFY', 'ITC', 'TCS']);
  });

  test('ties keep a stable symbol order', () {
    final flat = {'INFY': 10000, 'TCS': 10000, 'ITC': 10000};
    expect(order(HoldingsSort.initial, flat), ['INFY', 'ITC', 'TCS']);
  });

  test(
    'tapping the active key flips direction, a new key uses its default',
    () {
      final flipped = HoldingsSort.initial.select(HoldingsSortKey.pnl);
      expect(flipped.descending, isFalse);
      expect(flipped.select(HoldingsSortKey.symbol).descending, isFalse);
      expect(flipped.select(HoldingsSortKey.value).descending, isTrue);
    },
  );
}
