import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistRepository {
  Future<List<Watchlist>> getByUser(int userId);

  Future<Watchlist> addToNamedGroup({
    required int userId,
    required String name,
    required List<String> symbols,
  });

  Future<Watchlist> updateGroup({
    required int userId,
    required int groupId,
    required String name,
    required List<String> symbols,
  });

  Future<void> deleteGroup(int groupId);

  Future<void> removeSymbol({required int groupId, required String symbol});

  Future<void> reorderSymbols({
    required int groupId,
    required List<String> symbols,
  });
}
