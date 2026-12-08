import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';

class TradingState {
  const TradingState({
    required this.walletPaise,
    required this.holdings,
    required this.orders,
    required this.cartSymbols,
  });

  /// Opening demo wallet: ₹10,00,000.00
  static const openingWalletPaise = 100000000;

  final int walletPaise;
  final List<Holding> holdings;
  final List<TradeOrder> orders;
  final List<String> cartSymbols;

  Money get wallet => Money(walletPaise);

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
    int? walletPaise,
    List<Holding>? holdings,
    List<TradeOrder>? orders,
    List<String>? cartSymbols,
  }) {
    return TradingState(
      walletPaise: walletPaise ?? this.walletPaise,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      cartSymbols: cartSymbols ?? this.cartSymbols,
    );
  }
}
