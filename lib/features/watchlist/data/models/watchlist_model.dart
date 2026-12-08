import 'package:demo_trading/core/catalog/demo_stocks.dart';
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

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    final rawSymbols = json['symbols'];
    final symbols = <String>[];
    if (rawSymbols is List) {
      for (final item in rawSymbols) {
        if (item is String && item.isNotEmpty) {
          symbols.add(item);
        }
      }
    }
    return WatchlistModel(
      id: json['id'] is String ? json['id'] as String : '',
      name: json['name'] is String ? (json['name'] as String).trim() : '',
      symbols: symbols,
    );
  }

  factory WatchlistModel.fromEntity(Watchlist watchlist) {
    return WatchlistModel(
      id: watchlist.id,
      name: watchlist.name.trim(),
      symbols: _knownUnique(watchlist.symbols),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'symbols': symbols};
  }

  Watchlist toEntity() {
    return Watchlist(id: id, name: name, symbols: _knownUnique(symbols));
  }

  static List<String> _knownUnique(List<String> symbols) {
    final seen = <String>{};
    final result = <String>[];
    for (final symbol in symbols) {
      if (DemoStocks.symbols.contains(symbol) && seen.add(symbol)) {
        result.add(symbol);
      }
    }
    return result;
  }
}
