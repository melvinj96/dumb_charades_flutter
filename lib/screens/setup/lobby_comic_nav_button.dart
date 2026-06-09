import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/sfx_service.dart';

class LobbyComicNavButton extends StatefulWidget {
  const LobbyComicNavButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.showShine = false,
    this.showPlayIcon = false,
    this.enabled = true,
    /// Tighter padding and type for dense footers (e.g. How To Play).
    this.compact = false,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool showShine;
  final bool showPlayIcon;
  final bool enabled;
  final bool compact;

  @override
  State<LobbyComicNavButton> createState() => _LobbyComicNavButtonState();
}

class _LobbyComicNavButtonState extends State<LobbyComicNavButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _shineController;

  @override
  void initState() {
    super.initState();
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (widget.showShine) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _shineController.repeat(period: const Duration(seconds: 4));
      });
    }
  }

  @override
  void didUpdateWidget(LobbyComicNavButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showShine && !oldWidget.showShine && !_shineController.isAnimating) {
      _shineController.repeat(period: const Duration(seconds: 4));
    }
  }

  @override
  void dispose() {
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.enabled ? widget.color : const Color(0xFFD1D5DB);
    final vPad = widget.compact ? 12.0 : 20.0;
    final fontSize = widget.compact ? 22.0 : 28.0;
    final iconSize = widget.compact ? 28.0 : 36.0;
    final borderW = widget.compact ? 5.0 : 6.0;
    final shineW = widget.compact ? 64.0 : 80.0;
    final shineH = widget.compact ? 64.0 : 80.0;

    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _pressed = false);
              SfxService.playClick();
              widget.onTap?.call();
            }
          : null,
      onTapCancel: widget.enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(_pressed ? 4 : 0, _pressed ? 4 : 0, 0),
        child: Opacity(
          opacity: widget.enabled ? 1 : 0.6,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: vPad),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black, width: borderW),
              boxShadow: _pressed
                  ? const [BoxShadow(offset: Offset(2, 2), color: Colors.black)]
                  : const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (widget.showShine && widget.enabled)
                    AnimatedBuilder(
                      animation: _shineController,
                      builder: (context, _) {
                        final x = (_shineController.value * 2 - 1) * 300;
                        return Transform.translate(
                          offset: Offset(x, 0),
                          child: Transform(
                            transform: Matrix4.skewX(-0.35),
                            child: Container(
                              width: shineW,
                              height: shineH,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.showPlayIcon) ...[
                        Icon(Icons.play_arrow, color: Colors.white, size: iconSize),
                        SizedBox(width: widget.compact ? 4 : 8),
                      ],
                      Text(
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
