import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/game_constants.dart';

/// Slider index 0 = 0 skips; 1 = 1 skip; … 10 = 10 skips; 11 = unlimited.
int skipLimitFromSliderIndex(int index) {
  if (index >= GameConstants.maxSkipLimit + 1) {
    return GameConstants.skipLimitUnlimited;
  }
  return index;
}

int sliderIndexFromSkipLimit(int skipLimit) {
  if (skipLimit == GameConstants.skipLimitUnlimited) {
    return GameConstants.maxSkipLimit + 1;
  }
  return skipLimit;
}

String skipLimitDisplayLabel(int skipLimit) {
  if (skipLimit == GameConstants.skipLimitUnlimited) return 'UNLIMITED!';
  if (skipLimit == 0) return 'NONE!';
  if (skipLimit == 1) return '1 SKIP!';
  return '$skipLimit SKIPS!';
}

class LobbyComicSkipLimitSetting extends StatefulWidget {
  const LobbyComicSkipLimitSetting({
    super.key,
    required this.skipLimit,
    required this.onChange,
  });

  final int skipLimit;
  final void Function(int) onChange;

  @override
  State<LobbyComicSkipLimitSetting> createState() =>
      _LobbyComicSkipLimitSettingState();
}

class _LobbyComicSkipLimitSettingState extends State<LobbyComicSkipLimitSetting>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceOffset;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _bounceOffset = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sliderIndex = sliderIndexFromSkipLimit(widget.skipLimit);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black, width: 8),
            boxShadow: const [
              BoxShadow(offset: Offset(6, 6), color: Colors.black),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 4),
                  boxShadow: const [
                    BoxShadow(offset: Offset(3, 3), color: Colors.black),
                  ],
                ),
                child: Text(
                  'SKIPS PER TURN',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 26,
                    color: Colors.white,
                    shadows: const [
                      Shadow(offset: Offset(2, 2), color: Colors.black),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE68A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 4),
                  boxShadow: const [
                    BoxShadow(offset: Offset(4, 4), color: Colors.black),
                  ],
                ),
                child: Text(
                  skipLimitDisplayLabel(widget.skipLimit),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 48,
                    color: widget.skipLimit == GameConstants.skipLimitUnlimited
                        ? const Color(0xFF2563EB)
                        : widget.skipLimit == 0
                            ? const Color(0xFF9CA3AF)
                            : const Color(0xFFDC2626),
                    shadows: const [
                      Shadow(offset: Offset(3, 3), color: Colors.black),
                      Shadow(offset: Offset(4, 4), color: Color(0x4D000000)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12,
                  thumbShape: const _LobbyComicSkipThumbShape(),
                  activeTrackColor: const Color(0xFFFBBF24),
                  inactiveTrackColor: const Color(0xFFE5E7EB),
                  overlayShape: SliderComponentShape.noOverlay,
                ),
                child: Slider(
                  value: sliderIndex.toDouble(),
                  min: 0,
                  max: GameConstants.maxSkipLimit + 1,
                  divisions: GameConstants.maxSkipLimit + 1,
                  onChanged: (v) =>
                      widget.onChange(skipLimitFromSliderIndex(v.round())),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0', style: GoogleFonts.bangers(fontSize: 18)),
                    Text('∞', style: GoogleFonts.bangers(fontSize: 22)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'After max skips, only skipped titles are shown',
                textAlign: TextAlign.center,
                style: GoogleFonts.bangers(
                  fontSize: 14,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: AnimatedBuilder(
            animation: _bounceOffset,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _bounceOffset.value),
              child: child,
            ),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFF97316),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 4),
                boxShadow: const [
                  BoxShadow(offset: Offset(3, 3), color: Colors.black),
                ],
              ),
              alignment: Alignment.center,
              child: Text('SKIP!', style: GoogleFonts.bangers(fontSize: 12)),
            ),
          ),
        ),
      ],
    );
  }
}

class _LobbyComicSkipThumbShape extends SliderComponentShape {
  const _LobbyComicSkipThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(32, 32);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center + const Offset(2, 2), 16, Paint()..color = Colors.black);
    canvas.drawCircle(center, 16, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(
      center,
      16,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }
}
