import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

Future<T?> showSlidingUpSheet<T>({
  required BuildContext context,
  required Widget child,
  int animDuration = 400,
  Color? backgroundColor,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final sheetColor = backgroundColor ?? AppColors.surface;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    enableDrag: enableDrag,
    isDismissible: isDismissible,
    elevation: 2,
    clipBehavior: Clip.hardEdge,
    transitionAnimationController: AnimationController(
      vsync: Navigator.of(context),
      duration: Duration(milliseconds: animDuration),
    ),
    backgroundColor: sheetColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => ColoredBox(color: sheetColor, child: child),
  );
}
