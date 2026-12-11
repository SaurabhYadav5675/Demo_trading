import 'package:flutter/material.dart';

enum DialogAnimationType {
  fade,
  scale,
  slideFromBottom,
  slideFromTop,
  slideFromLeft,
  slideFromRight,
  scaleWithFade,
}

Future<T?> showAnimatedDialog<T>({
  required BuildContext context,
  required Widget child,
  DialogAnimationType animationType = DialogAnimationType.scaleWithFade,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0xB3000000),
  Duration duration = const Duration(milliseconds: 300),
  double horizontalPadding = 16,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor,
    transitionDuration: duration,
    pageBuilder: (dialogContext, _, _) {
      return Stack(
        fit: StackFit.expand,
        children: [
          if (barrierDismissible)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Material(
                type: MaterialType.transparency,
                elevation: 20,
                child: child,
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );

      switch (animationType) {
        case DialogAnimationType.fade:
          return FadeTransition(opacity: curve, child: child);

        case DialogAnimationType.scale:
          return ScaleTransition(
            scale: Tween(begin: 0.8, end: 1.0).animate(curve),
            child: child,
          );

        case DialogAnimationType.scaleWithFade:
          return FadeTransition(
            opacity: curve,
            child: ScaleTransition(
              scale: Tween(begin: .9, end: 1.0).animate(curve),
              child: child,
            ),
          );

        case DialogAnimationType.slideFromBottom:
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .15),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );

        case DialogAnimationType.slideFromTop:
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, -.15),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );

        case DialogAnimationType.slideFromLeft:
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(-.15, 0),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );

        case DialogAnimationType.slideFromRight:
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(.15, 0),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );
      }
    },
  );
}
