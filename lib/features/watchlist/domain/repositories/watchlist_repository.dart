import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistRepository {
  Future<List<Watchlist>> getAll();

  Future<List<Watchlist>> saveAll(List<Watchlist> watchlists);
}
