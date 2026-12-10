import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/widgets/app_bottom_nav_bar.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/cart/presentation/cart.dart';
import 'package:demo_trading/features/holdings/presentation/holdings.dart';
import 'package:demo_trading/features/home/data/datasources/stock_local_data_source.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/home/presentation/home.dart';
import 'package:demo_trading/features/profile/presentation/profile.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/watchlist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final stocks = await StockLocalDataSource(
      context.read<SqliteService>(),
    ).getActiveCatalog();
    if (!mounted) {
      return;
    }
    context.read<StockCatalog>().replace(stocks);
    await context.read<HomeCubit>().getDemo10();
    if (!mounted) {
      return;
    }
    final user = context.read<SessionCubit>().currentUser;
    if (user == null) {
      return;
    }
    await Future.wait([
      context.read<WatchlistCubit>().load(user.id),
      context.read<TradingCubit>().load(user.id),
    ]);
  }

  static const _pages = <Widget>[
    Home(),
    Holdings(),
    Watchlist(),
    Cart(),
    Profile(),
  ];

  static const _items = <BottomNavItem>[
    BottomNavItem(
      icon: Icons.home_filled,
      selectedIcon: Icons.home_filled,
      label: 'Home',
    ),
    BottomNavItem(
      icon: Icons.align_vertical_bottom_outlined,
      selectedIcon: Icons.align_vertical_bottom_outlined,
      label: 'Holdings',
    ),
    BottomNavItem(
      icon: Icons.bookmark_border,
      selectedIcon: Icons.bookmark_border,
      label: 'Watchlist',
    ),
    BottomNavItem(
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart_outlined,
      label: 'Cart',
    ),
    BottomNavItem(
      icon: Icons.person_outline,
      selectedIcon: Icons.person_outline,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppBottomNavBar(
        items: _items,
        selectedIndex: _index,
        onSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}
