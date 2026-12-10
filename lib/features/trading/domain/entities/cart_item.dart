import 'package:demo_trading/features/trading/domain/entities/order_side.dart';

/// An order staged in the in-memory cart (one per symbol).
class CartItem {
  const CartItem({
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  final String symbol;
  final OrderSide side;
  final int quantity;
}
