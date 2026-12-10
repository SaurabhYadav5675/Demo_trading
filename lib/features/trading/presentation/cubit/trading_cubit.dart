import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/features/trading/domain/entities/cart_item.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';
import 'package:demo_trading/features/trading/domain/entities/trading_snapshot.dart';
import 'package:demo_trading/features/trading/domain/repositories/trading_repository.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class PlaceOrderResult {
  const PlaceOrderResult();
}

class PlaceOrderBlocked extends PlaceOrderResult {
  const PlaceOrderBlocked(this.message);

  final String message;
}

class PlaceOrderFilled extends PlaceOrderResult {
  const PlaceOrderFilled(this.order);

  final TradeOrder order;
}

class TradingCubit extends Cubit<TradingState> {
  TradingCubit({
    required MarketFeed feed,
    required TradingRepository trading,
    required StockCatalog catalog,
  }) : _feed = feed,
       _trading = trading,
       _catalog = catalog,
       super(TradingState.empty);

  final MarketFeed _feed;
  final TradingRepository _trading;
  final StockCatalog _catalog;

  Future<void> load(int userId) async {
    final keepCart = state.userId == userId ? state.cart : const <CartItem>[];
    final snapshot = await _trading.load(userId);
    emit(_fromSnapshot(userId, snapshot, keepCart));
  }

  void clearSession() {
    emit(TradingState.empty);
  }

  /// Full check before an order fills, including the wallet balance.
  String? validate({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) {
    if (state.userId == null) {
      return 'Sign in to place an order';
    }
    final error = validateCartItem(
      symbol: symbol,
      side: side,
      quantity: quantity,
    );
    if (error != null) {
      return error;
    }
    final valuePaise = _feed.quoteOf(symbol)!.value.ltp.paise * quantity!;
    if (side == OrderSide.buy && valuePaise > state.wallet.paise) {
      return 'Order value exceeds available balance';
    }
    return null;
  }

  /// Check for staging in the cart: quantity × price must be above zero.
  /// Balance is checked only when the order is placed, since prices move.
  String? validateCartItem({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) {
    if (quantity == null || quantity < 1) {
      return 'Enter a whole quantity of 1 or more';
    }
    final quote = _feed.quoteOf(symbol);
    if (quote == null || _catalog.idOf(symbol) == null) {
      return 'This stock is not available';
    }
    if (quote.value.ltp.paise * quantity <= 0) {
      return 'Order value must be greater than zero';
    }
    if (side == OrderSide.sell) {
      final held = state.quantityHeld(symbol);
      if (held == 0) {
        return 'You do not hold this stock';
      }
      if (quantity > held) {
        return 'You hold only $held shares';
      }
    }
    return null;
  }

  Future<PlaceOrderResult> placeOrder({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) async {
    final error = validate(symbol: symbol, side: side, quantity: quantity);
    if (error != null) {
      return PlaceOrderBlocked(error);
    }
    final userId = state.userId!;
    final stockId = _catalog.idOf(symbol)!;
    final qty = quantity!;
    final ltpPaise = _feed.quoteOf(symbol)!.value.ltp.paise;
    try {
      final snapshot = await _trading.placeFill(
        userId: userId,
        stockId: stockId,
        symbol: symbol,
        side: side,
        quantity: qty,
        ltpPaise: ltpPaise,
      );
      emit(_fromSnapshot(userId, snapshot, state.cart));
      return PlaceOrderFilled(snapshot.orders.first);
    } catch (error, stack) {
      debugPrint('TradingCubit.placeOrder failed: $error\n$stack');
      return const PlaceOrderBlocked('Could not place this order');
    }
  }

  /// Adds or replaces the cart entry for [symbol]. Returns an error message
  /// when the item is not valid, otherwise null.
  String? saveToCart({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) {
    final error = validateCartItem(
      symbol: symbol,
      side: side,
      quantity: quantity,
    );
    if (error != null) {
      return error;
    }
    final item = CartItem(symbol: symbol, side: side, quantity: quantity!);
    final exists = state.inCart(symbol);
    emit(
      state.copyWith(
        cart: exists
            ? [
                for (final current in state.cart)
                  current.symbol == symbol ? item : current,
              ]
            : [...state.cart, item],
      ),
    );
    return null;
  }

  void removeFromCart(String symbol) {
    emit(
      state.copyWith(
        cart: [
          for (final item in state.cart)
            if (item.symbol != symbol) item,
        ],
      ),
    );
  }

  /// Places the staged order and drops it from the cart once filled.
  Future<PlaceOrderResult> placeCartItem(CartItem item) async {
    final result = await placeOrder(
      symbol: item.symbol,
      side: item.side,
      quantity: item.quantity,
    );
    if (result is PlaceOrderFilled) {
      removeFromCart(item.symbol);
    }
    return result;
  }

  TradingState _fromSnapshot(
    int userId,
    TradingSnapshot snapshot,
    List<CartItem> cart,
  ) {
    return TradingState(
      userId: userId,
      walletRupees: snapshot.walletRupees,
      holdings: snapshot.holdings,
      orders: snapshot.orders,
      cart: cart,
    );
  }
}
