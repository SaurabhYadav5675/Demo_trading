import 'package:demo_trading/core/providers_di/app_providers.dart';
import 'package:demo_trading/startup/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiRepositoryProvider(
      providers: AppProvidersInjector.repositories,
      child: MultiBlocProvider(
        providers: AppProvidersInjector.blocs,
        child: const SplashScreen(),
      ),
    ),
  );
}
