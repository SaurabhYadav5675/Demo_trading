import 'package:demo_trading/features/home/data/datasources/stock_local_data_source.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:demo_trading/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._dataSource);

  final StockLocalDataSource _dataSource;

  @override
  Future<List<Stock>> getActiveStocks() async {
    final models = await _dataSource.getActive();
    return [for (final model in models) model.toEntity()];
  }
}
