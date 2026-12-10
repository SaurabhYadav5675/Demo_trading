import 'package:flutter/material.dart';

Future<T?> showSlidingUpSheet<T>({
  required BuildContext context,
  required Widget child,
  int animDuration = 400,
  Color? backgroundColor,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final sheetColor = backgroundColor ?? Colors.white;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    enableDrag: enableDrag,
    isDismissible: isDismissible,
    elevation: 2,
    transitionAnimationController: AnimationController(
      vsync: Navigator.of(context),
      duration: Duration(milliseconds: animDuration),
    ),
    backgroundColor: sheetColor,
    builder: (context) => ColoredBox(color: sheetColor, child: child),
  );
}
