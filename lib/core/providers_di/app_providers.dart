import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/features/home/data/datasources/demo_stock_local_data_source.dart';
import 'package:demo_trading/features/home/data/repositories/home_repository_impl.dart';
import 'package:demo_trading/features/home/domain/usecases/get_demo_10.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// App-wide DI. Services go in [repositories], feature cubits in [blocs].
abstract final class AppProvidersInjector {
  static List<RepositoryProvider> get repositories => [
    RepositoryProvider<MarketFeed>(
      create: (_) => MarketFeed.start(),
      dispose: (feed) => feed.dispose(),
    ),
  ];

  static List<BlocProvider> get blocs => [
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
