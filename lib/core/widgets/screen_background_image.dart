import 'package:flutter/material.dart';

/// Full-screen bundled background image with safe layout and fallbacks.
class ScreenBackgroundImage extends StatefulWidget {
  const ScreenBackgroundImage({
    super.key,
    required this.assetPath,
    this.fallback = const _ComicGradientFallback(),
  });

  final String assetPath;
  final Widget fallback;

  @override
  State<ScreenBackgroundImage> createState() => _ScreenBackgroundImageState();
}

class _ScreenBackgroundImageState extends State<ScreenBackgroundImage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(AssetImage(widget.assetPath), context);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Image.asset(
        widget.assetPath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) {
          assert(() {
            debugPrint('ScreenBackgroundImage failed: ${widget.assetPath} — $error');
            return true;
          }());
          return widget.fallback;
        },
      ),
    );
  }
}

class _ComicGradientFallback extends StatelessWidget {
  const _ComicGradientFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9333EA), Color(0xFFEC4899), Color(0xFFF97316)],
        ),
      ),
    );
  }
}
