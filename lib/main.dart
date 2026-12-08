import 'package:demo_trading/core/providers_di/app_providers.dart';
import 'package:demo_trading/startup/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: AppProvidersInjector.items,
      child: const SplashScreen(),
    ),
  );
}
