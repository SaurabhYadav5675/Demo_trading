import 'package:demo_trading/core/theme/app_theme.dart';
import 'package:demo_trading/features/dashboard/presentation/dashboard.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Trading',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Dashboard(),
    );
  }
}
