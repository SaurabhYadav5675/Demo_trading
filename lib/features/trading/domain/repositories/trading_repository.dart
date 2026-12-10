import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trading_snapshot.dart';

abstract class TradingRepository {
  Future<TradingSnapshot> load(int userId);

  Future<TradingSnapshot> placeFill({
    required int userId,
    required int stockId,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int ltpPaise,
  });
}
