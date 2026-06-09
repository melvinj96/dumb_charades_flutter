import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/sfx_service.dart';

class HomeAnimatedComicButton extends StatefulWidget {
  const HomeAnimatedComicButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.delayMs,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final int delayMs;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<HomeAnimatedComicButton> createState() => _HomeAnimatedComicButtonState();
}

class _HomeAnimatedComicButtonState extends State<HomeAnimatedComicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slide;
  late Animation<double> _fade;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slide = Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vPad = widget.compact ? 12.0 : 20.0;
    final hPad = widget.compact ? 20.0 : 24.0;
    final fontSize = widget.compact ? 24.0 : 32.0;
    final iconSize = widget.compact ? 28.0 : 36.0;
    final borderW = widget.compact ? 5.0 : 6.0;
    final borderRadius = widget.compact ? 14.0 : 16.0;
    final iconGap = widget.compact ? 12.0 : 16.0;

    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            SfxService.playClick();
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            transform: Matrix4.translationValues(
              _pressed ? 4 : 0,
              _pressed ? 4 : 0,
              0,
            ),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: vPad, horizontal: hPad),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: Colors.black, width: borderW),
                boxShadow: _pressed
                    ? const [BoxShadow(offset: Offset(2, 2), color: Colors.black)]
                    : const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    right: 8,
                    child: Opacity(
                      opacity: 0.3,
                      child: Column(
                        children: [
                          for (int i = 0; i < 3; i++) ...[
                            Container(
                              width: (30 - i * 8).toDouble(),
                              height: 2,
                              color: Colors.black,
                            ),
                            if (i < 2) const SizedBox(height: 4),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.icon, color: Colors.white, size: iconSize),
                      SizedBox(width: iconGap),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.label,
                            style: GoogleFonts.bangers(
                              fontSize: fontSize,
                              color: Colors.white,
                              letterSpacing: widget.compact ? 1.2 : 2,
                              shadows: const [
                                Shadow(offset: Offset(3, 3), color: Colors.black),
                                Shadow(offset: Offset(-1, -1), color: Colors.black),
                                Shadow(offset: Offset(1, -1), color: Colors.black),
                                Shadow(offset: Offset(-1, 1), color: Colors.black),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
