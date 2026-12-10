import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/services/prefs/session_prefs.dart';
import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/features/auth/data/datasources/user_local_data_source.dart';
import 'package:demo_trading/features/auth/data/repositories/user_repository_impl.dart';
import 'package:demo_trading/features/auth/domain/repositories/user_repository.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/home/data/datasources/stock_local_data_source.dart';
import 'package:demo_trading/features/home/data/repositories/home_repository_impl.dart';
import 'package:demo_trading/features/home/domain/usecases/get_active_stocks.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/trading/data/datasources/trading_local_data_source.dart';
import 'package:demo_trading/features/trading/data/repositories/trading_repository_impl.dart';
import 'package:demo_trading/features/trading/domain/repositories/trading_repository.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:demo_trading/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:demo_trading/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// App-wide DI. Services go in [repositories], feature cubits in [blocs].
abstract final class AppProvidersInjector {
  static List<RepositoryProvider> repositories({
    required SqliteService sqlite,
    required SessionPrefs prefs,
    required StockCatalog catalog,
  }) => [
    RepositoryProvider<SqliteService>.value(value: sqlite),
    RepositoryProvider<SessionPrefs>.value(value: prefs),
    RepositoryProvider<StockCatalog>.value(value: catalog),
    RepositoryProvider<UserRepository>(
      create: (context) => UserRepositoryImpl(
        UserLocalDataSource(context.read<SqliteService>()),
      ),
    ),
    RepositoryProvider<WatchlistRepository>(
      create: (context) => WatchlistRepositoryImpl(
        WatchlistLocalDataSource(context.read<SqliteService>()),
      ),
    ),
    RepositoryProvider<TradingRepository>(
      create: (context) => TradingRepositoryImpl(
        TradingLocalDataSource(context.read<SqliteService>()),
      ),
    ),
    RepositoryProvider<MarketFeed>(
      create: (_) => MarketFeed.start(catalog.all),
      dispose: (feed) => feed.dispose(),
    ),
  ];

  static List<BlocProvider> get blocs => [
    BlocProvider<SessionCubit>(
      create: (context) => SessionCubit(
        prefs: context.read<SessionPrefs>(),
        users: context.read<UserRepository>(),
      ),
    ),
    BlocProvider<HomeCubit>(
      create: (context) => HomeCubit(
        getActiveStocks: GetActiveStocks(
          HomeRepositoryImpl(
            StockLocalDataSource(context.read<SqliteService>()),
          ),
        ),
        catalog: context.read<StockCatalog>(),
      ),
    ),
    BlocProvider<WatchlistCubit>(
      create: (context) => WatchlistCubit(context.read<WatchlistRepository>()),
    ),
    BlocProvider<TradingCubit>(
      create: (context) => TradingCubit(
        feed: context.read<MarketFeed>(),
        trading: context.read<TradingRepository>(),
        catalog: context.read<StockCatalog>(),
      ),
    ),
  ];
}
