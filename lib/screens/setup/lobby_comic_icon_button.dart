import 'package:flutter/material.dart';

import '../../services/sfx_service.dart';

class LobbyComicIconButton extends StatefulWidget {
  const LobbyComicIconButton({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  State<LobbyComicIconButton> createState() => _LobbyComicIconButtonState();
}

class _LobbyComicIconButtonState extends State<LobbyComicIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        SfxService.playClick();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(_pressed ? 2 : 0, _pressed ? 2 : 0, 0),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFFACC15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 4),
          boxShadow: _pressed
              ? const [BoxShadow(offset: Offset(1, 1), color: Colors.black)]
              : const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
        ),
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}
