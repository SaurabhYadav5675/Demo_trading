import 'package:demo_trading/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:demo_trading/features/watchlist/data/models/watchlist_model.dart';
import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';
import 'package:demo_trading/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  const WatchlistRepositoryImpl(this._dataSource);

  final WatchlistLocalDataSource _dataSource;

  @override
  Future<List<Watchlist>> getAll() async {
    final models = await _dataSource.read();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Watchlist>> saveAll(List<Watchlist> watchlists) async {
    final models = watchlists
        .map(WatchlistModel.fromEntity)
        .where((model) => model.id.isNotEmpty && model.name.isNotEmpty)
        .toList();
    await _dataSource.write(models);
    return models.map((model) => model.toEntity()).toList();
  }
}
