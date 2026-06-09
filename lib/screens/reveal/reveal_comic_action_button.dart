import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/sfx_service.dart';

class RevealComicActionButton extends StatefulWidget {
  const RevealComicActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.showShine = false,
    this.shineController,
    this.playClickSound = true,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool showShine;
  final AnimationController? shineController;
  final bool playClickSound;

  @override
  State<RevealComicActionButton> createState() => _RevealComicActionButtonState();
}

class _RevealComicActionButtonState extends State<RevealComicActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        if (widget.playClickSound) SfxService.playClick();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(_pressed ? 2 : 0, _pressed ? 2 : 0, 0),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black, width: 5),
            boxShadow: _pressed
                ? const [BoxShadow(offset: Offset(1, 1), color: Colors.black)]
                : const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.showShine && widget.shineController != null)
                  AnimatedBuilder(
                    animation: widget.shineController!,
                    builder: (context, _) {
                      final x = (widget.shineController!.value * 2 - 1) * 200;
                      return Transform.translate(
                        offset: Offset(x, 0),
                        child: Transform(
                          transform: Matrix4.skewX(-0.35),
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.5),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                Text(
                  widget.label,
                  style: GoogleFonts.bangers(
                    fontSize: 22,
                    color: Colors.white,
                    letterSpacing: 1.5,
                    shadows: const [
                      Shadow(offset: Offset(2, 2), color: Colors.black),
                      Shadow(offset: Offset(3, 3), color: Color(0x80000000)),
                      Shadow(offset: Offset(-1, -1), color: Colors.black),
                      Shadow(offset: Offset(1, -1), color: Colors.black),
                      Shadow(offset: Offset(-1, 1), color: Colors.black),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
