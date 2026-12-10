import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';
import 'package:demo_trading/features/trading/domain/entities/trading_snapshot.dart';
import 'package:demo_trading/features/trading/domain/repositories/trading_repository.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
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
    final keepCart = state.userId == userId ? state.cartSymbols : const <String>[];
    final snapshot = await _trading.load(userId);
    emit(_fromSnapshot(userId, snapshot, keepCart));
  }

  void clearSession() {
    emit(TradingState.empty);
  }

  String? validate({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) {
    if (state.userId == null) {
      return 'Sign in to place an order';
    }
    if (quantity == null || quantity < 1) {
      return 'Enter a whole quantity of 1 or more';
    }
    final quote = _feed.quoteOf(symbol);
    if (quote == null || _catalog.idOf(symbol) == null) {
      return 'This stock is not available';
    }
    final valuePaise = quote.value.ltp.paise * quantity;
    if (side == OrderSide.buy && valuePaise > state.wallet.paise) {
      return 'Order value exceeds available balance';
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
      emit(_fromSnapshot(userId, snapshot, state.cartSymbols));
      return PlaceOrderFilled(snapshot.orders.first);
    } catch (_) {
      return const PlaceOrderBlocked('Could not place this order');
    }
  }

  void addToCart(String symbol) {
    if (state.inCart(symbol)) {
      return;
    }
    emit(state.copyWith(cartSymbols: [...state.cartSymbols, symbol]));
  }

  void removeFromCart(String symbol) {
    emit(
      state.copyWith(
        cartSymbols: [
          for (final item in state.cartSymbols)
            if (item != symbol) item,
        ],
      ),
    );
  }

  TradingState _fromSnapshot(
    int userId,
    TradingSnapshot snapshot,
    List<String> cartSymbols,
  ) {
    return TradingState(
      userId: userId,
      walletRupees: snapshot.walletRupees,
      holdings: snapshot.holdings,
      orders: snapshot.orders,
      cartSymbols: cartSymbols,
    );
  }
}
