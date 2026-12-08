import 'package:demo_trading/core/widgets/app_bottom_nav_bar.dart';
import 'package:demo_trading/features/cart/presentation/cart.dart';
import 'package:demo_trading/features/holdings/presentation/holdings.dart';
import 'package:demo_trading/features/home/presentation/home.dart';
import 'package:demo_trading/features/profile/presentation/profile.dart';
import 'package:demo_trading/features/watchlist/presentation/watchlist.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _index = 0;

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
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppBottomNavBar(
        items: _items,
        selectedIndex: _index,
        onSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}
