import 'package:demo_trading/features/home/data/datasources/demo_stock_local_data_source.dart';
import 'package:demo_trading/features/home/data/repositories/home_repository_impl.dart';
import 'package:demo_trading/features/home/domain/usecases/get_demo_10.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';

/// Cubits for the whole providers_di. Register each feature bloc here.
abstract final class AppProvidersInjector {
  static List<SingleChildWidget> get items => [
    BlocProvider<HomeCubit>(
      create: (_) => HomeCubit(
        GetDemo10(HomeRepositoryImpl(const DemoStockLocalDataSource())),
      ),
    ),
  ];
}
