import 'package:flutter/material.dart';

/// Gentle looping scale pulse for home screen CTAs.
class HomePulse extends StatelessWidget {
  const HomePulse({
    super.key,
    required this.scale,
    required this.child,
  });

  final Animation<double> scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: scale, child: child);
  }
}
