import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/services/prefs/session_prefs.dart';
import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/features/auth/data/datasources/user_local_data_source.dart';
import 'package:demo_trading/features/auth/data/repositories/user_repository_impl.dart';
import 'package:demo_trading/features/auth/domain/repositories/user_repository.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/home/data/datasources/demo_stock_local_data_source.dart';
import 'package:demo_trading/features/home/data/repositories/home_repository_impl.dart';
import 'package:demo_trading/features/home/domain/usecases/get_demo_10.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// App-wide DI. Services go in [repositories], feature cubits in [blocs].
abstract final class AppProvidersInjector {
  static List<RepositoryProvider> repositories({
    required SqliteService sqlite,
    required SessionPrefs prefs,
  }) => [
    RepositoryProvider<SqliteService>.value(value: sqlite),
    RepositoryProvider<SessionPrefs>.value(value: prefs),
    RepositoryProvider<UserRepository>(
      create: (context) => UserRepositoryImpl(
        UserLocalDataSource(context.read<SqliteService>()),
      ),
    ),
    RepositoryProvider<MarketFeed>(
      create: (_) => MarketFeed.start(),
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
      create: (_) => HomeCubit(
        GetDemo10(HomeRepositoryImpl(const DemoStockLocalDataSource())),
      ),
    ),
    BlocProvider<WatchlistCubit>(create: (_) => WatchlistCubit()),
    BlocProvider<TradingCubit>(
      create: (context) => TradingCubit(context.read<MarketFeed>()),
    ),
  ];
}
