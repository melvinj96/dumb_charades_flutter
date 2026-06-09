import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ComicChip extends StatelessWidget {
  const ComicChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.comicYellow : AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.comicBlack,
            width: selected ? 3 : 2,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: AppTheme.comicBlack,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 15,
            color: AppTheme.comicBlack,
          ),
        ),
      ),
    );
  }
}
