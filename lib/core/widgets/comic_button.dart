import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../services/sfx_service.dart';

enum ComicButtonVariant { primary, secondary, danger, success }

class ComicButton extends StatelessWidget {
  const ComicButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ComicButtonVariant.primary,
    this.icon,
    this.expanded = true,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final ComicButtonVariant variant;
  final IconData? icon;
  final bool expanded;
  final bool enabled;

  Color get _fill {
    switch (variant) {
      case ComicButtonVariant.primary:
        return AppTheme.comicGreen;
      case ComicButtonVariant.secondary:
        return AppTheme.comicBlue;
      case ComicButtonVariant.danger:
        return const Color(0xFFEF476F);
      case ComicButtonVariant.success:
        return AppTheme.comicGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: enabled
          ? () {
              SfxService.playClick();
              onPressed?.call();
            }
          : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: _fill,
        foregroundColor: AppTheme.comicBlack,
        disabledBackgroundColor: Colors.grey.shade400,
        minimumSize: Size(expanded ? double.infinity : 0, 52),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 22),
            const SizedBox(width: 8),
          ],
          Text(label),
        ],
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
