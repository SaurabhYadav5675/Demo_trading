import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';

sealed class WatchlistState {
  const WatchlistState();
}

class WatchlistLoading extends WatchlistState {
  const WatchlistLoading();
}

class WatchlistReady extends WatchlistState {
  const WatchlistReady({required this.watchlists, required this.selectedId});

  final List<Watchlist> watchlists;
  final String? selectedId;

  Watchlist? get selected {
    for (final watchlist in watchlists) {
      if (watchlist.id == selectedId) {
        return watchlist;
      }
    }
    return watchlists.isEmpty ? null : watchlists.first;
  }
}

class WatchlistFailure extends WatchlistState {
  const WatchlistFailure(this.message);

  final String message;
}
