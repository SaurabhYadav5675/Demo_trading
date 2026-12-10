import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';

class TradingSnapshot {
  const TradingSnapshot({
    required this.walletRupees,
    required this.holdings,
    required this.orders,
  });

  final double walletRupees;
  final List<Holding> holdings;
  final List<TradeOrder> orders;
}
