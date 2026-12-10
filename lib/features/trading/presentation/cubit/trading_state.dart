import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';

class TradingState {
  const TradingState({
    required this.userId,
    required this.walletRupees,
    required this.holdings,
    required this.orders,
    required this.cartSymbols,
  });

  static const empty = TradingState(
    userId: null,
    walletRupees: 0,
    holdings: [],
    orders: [],
    cartSymbols: [],
  );

  final int? userId;
  final double walletRupees;
  final List<Holding> holdings;
  final List<TradeOrder> orders;
  final List<String> cartSymbols;

  Money get wallet => Money.fromRupees(walletRupees);

  Holding? holdingOf(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) {
        return holding;
      }
    }
    return null;
  }

  int quantityHeld(String symbol) => holdingOf(symbol)?.quantity ?? 0;

  bool inCart(String symbol) => cartSymbols.contains(symbol);

  TradingState copyWith({
    int? userId,
    double? walletRupees,
    List<Holding>? holdings,
    List<TradeOrder>? orders,
    List<String>? cartSymbols,
  }) {
    return TradingState(
      userId: userId ?? this.userId,
      walletRupees: walletRupees ?? this.walletRupees,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      cartSymbols: cartSymbols ?? this.cartSymbols,
    );
  }
}
