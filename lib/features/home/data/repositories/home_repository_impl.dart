import 'package:demo_trading/features/home/data/datasources/demo_stock_local_data_source.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:demo_trading/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._dataSource);

  final DemoStockLocalDataSource _dataSource;

  @override
  Future<List<Stock>> getDemo10() async {
    final models = await _dataSource.getDemo10();
    return models.map((model) => model.toEntity()).toList();
  }
}
