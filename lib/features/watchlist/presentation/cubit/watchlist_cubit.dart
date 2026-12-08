import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit()
    : super(const WatchlistReady(watchlists: [], selectedId: null));

  /// Keeps the in-memory list. Storage will be added with SQLite later.
  Future<void> load() async {
    if (state is WatchlistReady) {
      return;
    }
    emit(const WatchlistReady(watchlists: [], selectedId: null));
  }

  void select(String id) {
    final current = state;
    if (current is! WatchlistReady || current.selectedId == id) {
      return;
    }
    emit(WatchlistReady(watchlists: current.watchlists, selectedId: id));
  }

  Future<void> create({
    required String name,
    required List<String> symbols,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final existing = _currentLists();
    final created = Watchlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
      symbols: List<String>.of(symbols),
    );
    emit(
      WatchlistReady(
        watchlists: [...existing, created],
        selectedId: created.id,
      ),
    );
  }

  Future<void> rename({required String id, required String name}) async {
    final trimmed = name.trim();
    final current = state;
    if (current is! WatchlistReady || trimmed.isEmpty) {
      return;
    }
    final next = [
      for (final watchlist in current.watchlists)
        if (watchlist.id == id)
          watchlist.copyWith(name: trimmed)
        else
          watchlist,
    ];
    emit(WatchlistReady(watchlists: next, selectedId: current.selectedId));
  }

  Future<void> update({
    required String id,
    required String name,
    required List<String> symbols,
  }) async {
    final trimmed = name.trim();
    final current = state;
    if (current is! WatchlistReady || trimmed.isEmpty) {
      return;
    }
    final next = [
      for (final watchlist in current.watchlists)
        if (watchlist.id == id)
          watchlist.copyWith(name: trimmed, symbols: List<String>.of(symbols))
        else
          watchlist,
    ];
    emit(WatchlistReady(watchlists: next, selectedId: id));
  }

  Future<void> delete(String id) async {
    final current = state;
    if (current is! WatchlistReady) {
      return;
    }
    final next = [
      for (final watchlist in current.watchlists)
        if (watchlist.id != id) watchlist,
    ];
    final selectedId = current.selectedId == id
        ? (next.isEmpty ? null : next.first.id)
        : current.selectedId;
    emit(WatchlistReady(watchlists: next, selectedId: selectedId));
  }

  Future<void> removeSymbol({
    required String id,
    required String symbol,
  }) async {
    final current = state;
    if (current is! WatchlistReady) {
      return;
    }
    final next = [
      for (final watchlist in current.watchlists)
        if (watchlist.id == id)
          watchlist.copyWith(
            symbols: [
              for (final item in watchlist.symbols)
                if (item != symbol) item,
            ],
          )
        else
          watchlist,
    ];
    emit(WatchlistReady(watchlists: next, selectedId: current.selectedId));
  }

  Future<void> reorder({
    required String id,
    required int oldIndex,
    required int newIndex,
  }) async {
    final current = state;
    if (current is! WatchlistReady) {
      return;
    }
    var target = newIndex;
    if (target > oldIndex) {
      target -= 1;
    }
    final next = [
      for (final watchlist in current.watchlists)
        if (watchlist.id == id)
          watchlist.copyWith(
            symbols: _moved(watchlist.symbols, oldIndex, target),
          )
        else
          watchlist,
    ];
    emit(WatchlistReady(watchlists: next, selectedId: current.selectedId));
  }

  List<Watchlist> _currentLists() {
    final current = state;
    if (current is WatchlistReady) {
      return current.watchlists;
    }
    return const [];
  }

  List<String> _moved(List<String> symbols, int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        newIndex < 0 ||
        oldIndex >= symbols.length ||
        newIndex >= symbols.length ||
        oldIndex == newIndex) {
      return symbols;
    }
    final next = List<String>.of(symbols);
    final symbol = next.removeAt(oldIndex);
    next.insert(newIndex, symbol);
    return next;
  }
}
