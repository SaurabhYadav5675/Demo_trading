import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart';
import 'package:demo_trading/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit(this._repository)
    : super(const WatchlistReady(watchlists: [], selectedId: null));

  final WatchlistRepository _repository;
  int? _userId;

  Future<void> load(int userId, {String? selectedId}) async {
    _userId = userId;
    final selected = selectedId ??
        switch (state) {
          WatchlistReady(:final selectedId) => selectedId,
          _ => null,
        };
    emit(const WatchlistLoading());
    try {
      final watchlists = await _repository.getByUser(userId);
      emit(
        WatchlistReady(
          watchlists: watchlists,
          selectedId: _pickSelected(watchlists, selected),
        ),
      );
    } catch (_) {
      emit(const WatchlistFailure('Could not load watchlists'));
    }
  }

  void clearSession() {
    _userId = null;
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
    final userId = _userId;
    final trimmed = name.trim();
    if (userId == null || trimmed.isEmpty || symbols.isEmpty) {
      return;
    }
    final created = await _repository.addToNamedGroup(
      userId: userId,
      name: trimmed,
      symbols: symbols,
    );
    await load(userId, selectedId: created.id);
  }

  Future<void> rename({required String id, required String name}) async {
    final userId = _userId;
    final groupId = int.tryParse(id);
    final trimmed = name.trim();
    final current = state;
    if (userId == null ||
        groupId == null ||
        trimmed.isEmpty ||
        current is! WatchlistReady) {
      return;
    }
    Watchlist? watchlist;
    for (final item in current.watchlists) {
      if (item.id == id) {
        watchlist = item;
        break;
      }
    }
    if (watchlist == null) {
      return;
    }
    await _repository.updateGroup(
      userId: userId,
      groupId: groupId,
      name: trimmed,
      symbols: watchlist.symbols,
    );
    await load(userId);
  }

  Future<void> update({
    required String id,
    required String name,
    required List<String> symbols,
  }) async {
    final userId = _userId;
    final groupId = int.tryParse(id);
    final trimmed = name.trim();
    if (userId == null || groupId == null || trimmed.isEmpty) {
      return;
    }
    await _repository.updateGroup(
      userId: userId,
      groupId: groupId,
      name: trimmed,
      symbols: symbols,
    );
    await load(userId);
  }

  Future<void> delete(String id) async {
    final userId = _userId;
    final groupId = int.tryParse(id);
    if (userId == null || groupId == null) {
      return;
    }
    await _repository.deleteGroup(groupId);
    await load(userId);
  }

  Future<void> removeSymbol({
    required String id,
    required String symbol,
  }) async {
    final userId = _userId;
    final groupId = int.tryParse(id);
    if (userId == null || groupId == null) {
      return;
    }
    await _repository.removeSymbol(groupId: groupId, symbol: symbol);
    await load(userId);
  }

  Future<void> reorder({
    required String id,
    required int oldIndex,
    required int newIndex,
  }) async {
    final userId = _userId;
    final groupId = int.tryParse(id);
    final current = state;
    if (userId == null || groupId == null || current is! WatchlistReady) {
      return;
    }
    var target = newIndex;
    if (target > oldIndex) {
      target -= 1;
    }
    final watchlist = current.selected;
    if (watchlist == null || watchlist.id != id) {
      return;
    }
    final symbols = _moved(watchlist.symbols, oldIndex, target);
    emit(
      WatchlistReady(
        watchlists: [
          for (final item in current.watchlists)
            if (item.id == id) item.copyWith(symbols: symbols) else item,
        ],
        selectedId: current.selectedId,
      ),
    );
    await _repository.reorderSymbols(groupId: groupId, symbols: symbols);
  }

  String? _pickSelected(List<Watchlist> watchlists, String? previous) {
    if (watchlists.isEmpty) {
      return null;
    }
    for (final watchlist in watchlists) {
      if (watchlist.id == previous) {
        return previous;
      }
    }
    return watchlists.first.id;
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
