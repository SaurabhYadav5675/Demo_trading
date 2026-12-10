import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';

/// Thrown when a user already has a watchlist with this name (case-insensitive).
class DuplicateWatchlistNameException implements Exception {
  const DuplicateWatchlistNameException(this.name);

  final String name;

  @override
  String toString() => 'A watchlist named "$name" already exists';
}

abstract class WatchlistRepository {
  Future<List<Watchlist>> getByUser(int userId);

  /// Throws [DuplicateWatchlistNameException] if the name is taken.
  Future<Watchlist> createGroup({
    required int userId,
    required String name,
    required List<String> symbols,
  });

  /// Throws [DuplicateWatchlistNameException] if another group has the name.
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
