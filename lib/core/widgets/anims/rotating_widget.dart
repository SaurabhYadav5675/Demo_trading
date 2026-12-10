import 'dart:math';

import 'package:flutter/material.dart';

class RotatingWidget extends StatefulWidget {
  const RotatingWidget({
    super.key,
    required this.child,
    required this.onSuccess,
    this.rotations = 1,
    this.rotationDuration = const Duration(milliseconds: 500),
    this.exitDuration = const Duration(milliseconds: 350),
  });

  final Widget child;
  final VoidCallback onSuccess;
  final int rotations;
  final Duration rotationDuration;
  final Duration exitDuration;

  @override
  State<RotatingWidget> createState() => _RotatingWidgetState();
}

class _RotatingWidgetState extends State<RotatingWidget>
    with TickerProviderStateMixin {
  late final AnimationController _rotateController;
  late final AnimationController _exitController;
  late final Animation<double> _rotation;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  var _isAnimating = false;
  var _callbackCalled = false;

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
      vsync: this,
      duration: widget.rotationDuration,
    );
    _exitController = AnimationController(
      vsync: this,
      duration: widget.exitDuration,
    );
    _rotation = Tween<double>(
      begin: 0,
      end: widget.rotations * 2 * pi,
    ).animate(CurvedAnimation(parent: _rotateController, curve: Curves.linear));
    _scale = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeIn));
    _opacity = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeOut));
    _rotateController.addStatusListener(_onRotateStatusChanged);
    _exitController.addListener(_onExitTick);
  }

  void _onRotateStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _exitController.forward();
    }
  }

  void _onExitTick() {
    if (_callbackCalled || !mounted || _exitController.value < 0.7) {
      return;
    }
    _callbackCalled = true;
    widget.onSuccess();
  }

  void _startAnimation() {
    if (_isAnimating) {
      return;
    }
    _isAnimating = true;
    _rotateController.forward();
  }

  @override
  void dispose() {
    _rotateController.removeStatusListener(_onRotateStatusChanged);
    _exitController.removeListener(_onExitTick);
    _rotateController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TickerMode(
      enabled: true,
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
          animation: Listenable.merge([_rotateController, _exitController]),
          builder: (context, child) {
            final isExiting =
                _exitController.isAnimating || _exitController.isCompleted;
            return Opacity(
              opacity: isExiting ? _opacity.value : 1,
              child: Transform.scale(
                scale: isExiting ? _scale.value : 1,
                child: Transform.rotate(
                  angle: _rotation.value,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _startAnimation,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
