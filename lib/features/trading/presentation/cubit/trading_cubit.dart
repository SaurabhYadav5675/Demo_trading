import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';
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
  TradingCubit(this._feed)
    : super(
        const TradingState(
          walletPaise: TradingState.openingWalletPaise,
          holdings: [],
          orders: [],
          cartSymbols: [],
        ),
      );

  final MarketFeed _feed;

  String? validate({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) {
    if (quantity == null || quantity < 1) {
      return 'Enter a whole quantity of 1 or more';
    }
    final quote = _feed.quoteOf(symbol);
    if (quote == null) {
      return 'This stock is not available';
    }
    final valuePaise = quote.value.ltp.paise * quantity;
    if (side == OrderSide.buy && valuePaise > state.walletPaise) {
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

  PlaceOrderResult placeOrder({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) {
    final error = validate(symbol: symbol, side: side, quantity: quantity);
    if (error != null) {
      return PlaceOrderBlocked(error);
    }
    final qty = quantity!;
    final quote = _feed.quoteOf(symbol)!.value;
    final ltpPaise = quote.ltp.paise;
    final valuePaise = ltpPaise * qty;
    final order = TradeOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: qty,
      ltpPaise: ltpPaise,
      valuePaise: valuePaise,
      placedAt: DateTime.now(),
    );

    if (side == OrderSide.buy) {
      emit(
        state.copyWith(
          walletPaise: state.walletPaise - valuePaise,
          holdings: _afterBuy(symbol, qty, ltpPaise),
          orders: [order, ...state.orders],
        ),
      );
    } else {
      emit(
        state.copyWith(
          walletPaise: state.walletPaise + valuePaise,
          holdings: _afterSell(symbol, qty),
          orders: [order, ...state.orders],
        ),
      );
    }
    return PlaceOrderFilled(order);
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

  List<Holding> _afterBuy(String symbol, int qty, int ltpPaise) {
    final current = state.holdingOf(symbol);
    if (current == null) {
      return [
        ...state.holdings,
        Holding(symbol: symbol, quantity: qty, avgPaise: ltpPaise),
      ];
    }
    final newQty = current.quantity + qty;
    final avgPaise = Money.divideHalfUp(
      current.quantity * current.avgPaise + qty * ltpPaise,
      newQty,
    );
    return [
      for (final holding in state.holdings)
        if (holding.symbol == symbol)
          holding.copyWith(quantity: newQty, avgPaise: avgPaise)
        else
          holding,
    ];
  }

  List<Holding> _afterSell(String symbol, int qty) {
    return [
      for (final holding in state.holdings)
        if (holding.symbol != symbol)
          holding
        else if (holding.quantity > qty)
          holding.copyWith(quantity: holding.quantity - qty),
    ];
  }
}
