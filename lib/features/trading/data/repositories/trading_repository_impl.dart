import 'package:demo_trading/features/trading/data/datasources/trading_local_data_source.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trading_snapshot.dart';
import 'package:demo_trading/features/trading/domain/repositories/trading_repository.dart';

class TradingRepositoryImpl implements TradingRepository {
  const TradingRepositoryImpl(this._dataSource);

  final TradingLocalDataSource _dataSource;

  @override
  Future<TradingSnapshot> load(int userId) => _dataSource.load(userId);

  @override
  Future<TradingSnapshot> placeFill({
    required int userId,
    required int stockId,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int ltpPaise,
  }) {
    return _dataSource.placeFill(
      userId: userId,
      stockId: stockId,
      symbol: symbol,
      side: side,
      quantity: quantity,
      ltpPaise: ltpPaise,
    );
  }
}
