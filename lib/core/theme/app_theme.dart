import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const seed = Color(0xFF065C57);
    final scheme = ColorScheme.fromSeed(seedColor: seed);

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white.withValues(alpha: 0.8),
    );
  }
}
