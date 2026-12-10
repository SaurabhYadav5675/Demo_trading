import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/features/home/domain/usecases/get_active_stocks.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetActiveStocks getActiveStocks,
    required StockCatalog catalog,
  }) : _getActiveStocks = getActiveStocks,
       _catalog = catalog,
       super(const HomeLoading());

  final GetActiveStocks _getActiveStocks;
  final StockCatalog _catalog;

  /// Single SQLite read for the stock book; also refreshes [StockCatalog].
  Future<void> loadStocks() async {
    emit(const HomeLoading());
    try {
      final stocks = await _getActiveStocks();
      _catalog.replace([
        for (final stock in stocks)
          CatalogStock(
            id: stock.id,
            symbol: stock.symbol,
            name: stock.name,
            ltpPaise: stock.openingPrice.paise,
          ),
      ]);
      emit(HomeLoaded(stocks));
    } catch (error, stack) {
      debugPrint('HomeCubit.loadStocks failed: $error\n$stack');
      emit(const HomeFailure('Could not load stocks'));
    }
  }
}
