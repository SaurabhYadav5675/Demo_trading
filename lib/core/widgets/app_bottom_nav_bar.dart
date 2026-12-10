import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class BottomNavItem {
  const BottomNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.selectedColor,
    this.unselectedColor,
    this.selectedFontSize = 12,
    this.unselectedFontSize = 11,
    this.backgroundColor = AppColors.surface,
  });

  final List<BottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color? selectedColor;
  final Color? unselectedColor;
  final double selectedFontSize;
  final double unselectedFontSize;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = selectedColor ?? scheme.primary;
    final idleColor = unselectedColor ?? scheme.onSurfaceVariant;

    return Material(
      color: backgroundColor,
      elevation: 8,
      shadowColor: AppColors.shadow,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavTile(
                    item: items[index],
                    selected: index == selectedIndex,
                    activeColor: activeColor,
                    idleColor: idleColor,
                    selectedFontSize: selectedFontSize,
                    unselectedFontSize: unselectedFontSize,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.idleColor,
    required this.selectedFontSize,
    required this.unselectedFontSize,
    required this.onTap,
  });

  final BottomNavItem item;
  final bool selected;
  final Color activeColor;
  final Color idleColor;
  final double selectedFontSize;
  final double unselectedFontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : idleColor;

    return InkWell(
      onTap: onTap,
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? item.selectedIcon : item.icon,
              color: color,
              size: 24,
              fontWeight: FontWeight(selected ? 500 : 400),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: selected ? selectedFontSize : unselectedFontSize,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
