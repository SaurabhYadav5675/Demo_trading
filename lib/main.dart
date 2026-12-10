import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/providers_di/app_providers.dart';
import 'package:demo_trading/core/services/prefs/session_prefs.dart';
import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/widgets/stock_logo.dart';
import 'package:demo_trading/features/home/data/datasources/stock_local_data_source.dart';
import 'package:demo_trading/startup/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sqlite = await SqliteService.open();
  final prefs = await SessionPrefs.open();
  await StockLogo.preload();
  final catalog = StockCatalog(
    await StockLocalDataSource(sqlite).getActiveCatalog(),
  );

  runApp(
    MultiRepositoryProvider(
      providers: AppProvidersInjector.repositories(
        sqlite: sqlite,
        prefs: prefs,
        catalog: catalog,
      ),
      child: MultiBlocProvider(
        providers: AppProvidersInjector.blocs,
        child: const SplashScreen(),
      ),
    ),
  );
}
