import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/domain/entities/cart_item.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';

class TradingState {
  const TradingState({
    required this.userId,
    required this.walletRupees,
    required this.holdings,
    required this.orders,
    required this.cart,
  });

  static const empty = TradingState(
    userId: null,
    walletRupees: 0,
    holdings: [],
    orders: [],
    cart: [],
  );

  final int? userId;
  final double walletRupees;
  final List<Holding> holdings;
  final List<TradeOrder> orders;
  final List<CartItem> cart;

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

  CartItem? cartItemOf(String symbol) {
    for (final item in cart) {
      if (item.symbol == symbol) {
        return item;
      }
    }
    return null;
  }

  bool inCart(String symbol) => cartItemOf(symbol) != null;

  TradingState copyWith({
    int? userId,
    double? walletRupees,
    List<Holding>? holdings,
    List<TradeOrder>? orders,
    List<CartItem>? cart,
  }) {
    return TradingState(
      userId: userId ?? this.userId,
      walletRupees: walletRupees ?? this.walletRupees,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      cart: cart ?? this.cart,
    );
  }
}
