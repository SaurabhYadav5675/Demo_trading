import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';

class WatchlistModel {
  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
  });

  final String id;
  final String name;
  final List<String> symbols;

  Watchlist toEntity() {
    return Watchlist(id: id, name: name, symbols: List<String>.of(symbols));
  }
}
