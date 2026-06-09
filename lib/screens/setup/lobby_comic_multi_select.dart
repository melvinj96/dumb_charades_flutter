import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/sfx_service.dart';

class LobbyComicMultiSelect extends StatelessWidget {
  const LobbyComicMultiSelect({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final List<String> options;
  final List<String> selected;
  final void Function(String) onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 8),
        boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
        children: options
            .map(
              (option) => LobbyComicChip(
                label: option,
                isSelected: selected.contains(option),
                onTap: () => onToggle(option),
              ),
            )
            .toList(),
      ),
    );
  }
}

class LobbyComicChip extends StatefulWidget {
  const LobbyComicChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<LobbyComicChip> createState() => _LobbyComicChipState();
}

class _LobbyComicChipState extends State<LobbyComicChip> with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _checkController;
  late Animation<double> _checkScale;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.isSelected ? 1.0 : 0.0,
    );
    _checkScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );
  }

  @override
  void didUpdateWidget(LobbyComicChip old) {
    super.didUpdateWidget(old);
    if (widget.isSelected != old.isSelected) {
      if (widget.isSelected) {
        _checkController.forward();
      } else {
        _checkController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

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
        transform: Matrix4.translationValues(_pressed ? 1 : 0, _pressed ? 1 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: widget.isSelected ? const Color(0xFFFACC15) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 4),
          boxShadow: _pressed
              ? const [BoxShadow(offset: Offset(1, 1), color: Colors.black)]
              : const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: GoogleFonts.bangers(
                  fontSize: 20,
                  color: Colors.black,
                  shadows: widget.isSelected
                      ? [const Shadow(offset: Offset(2, 2), color: Color(0x33000000))]
                      : null,
                ),
              ),
            ),
            ScaleTransition(
              scale: _checkScale,
              child: const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Text('✓', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
