import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ComicBackground extends StatelessWidget {
  const ComicBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.gradientBackground(),
      child: CustomPaint(
        painter: _HalftonePainter(),
        child: child,
      ),
    );
  }
}

class _HalftonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.comicBlack.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    const spacing = 12.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
