import 'package:demo_trading/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';
import 'package:demo_trading/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  const WatchlistRepositoryImpl(this._dataSource);

  final WatchlistLocalDataSource _dataSource;

  @override
  Future<List<Watchlist>> getByUser(int userId) async {
    final models = await _dataSource.getByUser(userId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Watchlist> addToNamedGroup({
    required int userId,
    required String name,
    required List<String> symbols,
  }) async {
    final model = await _dataSource.addToNamedGroup(
      userId: userId,
      name: name,
      symbols: symbols,
    );
    return model.toEntity();
  }

  @override
  Future<Watchlist> updateGroup({
    required int userId,
    required int groupId,
    required String name,
    required List<String> symbols,
  }) async {
    final model = await _dataSource.updateGroup(
      userId: userId,
      groupId: groupId,
      name: name,
      symbols: symbols,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteGroup(int groupId) {
    return _dataSource.deleteGroup(groupId);
  }

  @override
  Future<void> removeSymbol({required int groupId, required String symbol}) {
    return _dataSource.removeSymbol(groupId: groupId, symbol: symbol);
  }

  @override
  Future<void> reorderSymbols({
    required int groupId,
    required List<String> symbols,
  }) {
    return _dataSource.reorderSymbols(groupId: groupId, symbols: symbols);
  }
}
