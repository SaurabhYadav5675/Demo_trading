import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';

class TradeOrder {
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.ltpPaise,
    required this.valuePaise,
    required this.placedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int ltpPaise;
  final int valuePaise;
  final DateTime placedAt;

  Money get ltp => Money(ltpPaise);

  Money get value => Money(valuePaise);
}
