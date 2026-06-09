import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LobbyComicTimerSetting extends StatefulWidget {
  const LobbyComicTimerSetting({
    super.key,
    required this.minutes,
    required this.onChange,
  });

  final int minutes;
  final void Function(int) onChange;

  @override
  State<LobbyComicTimerSetting> createState() => _LobbyComicTimerSettingState();
}

class _LobbyComicTimerSettingState extends State<LobbyComicTimerSetting>
    with SingleTickerProviderStateMixin {
  late AnimationController _zapController;
  late Animation<double> _zapRotation;

  @override
  void initState() {
    super.initState();
    _zapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _zapRotation = Tween<double>(begin: -0.26, end: 0.26).animate(
      CurvedAnimation(parent: _zapController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _zapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black, width: 8),
            boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 4),
                  boxShadow: const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
                ),
                child: Text(
                  'TIMER',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bangers(
                    fontSize: 28,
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
                  color: const Color(0xFFFDE047),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 4),
                  boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ...List.generate(5, (i) {
                      return Positioned(
                        top: (i * 15 + 10).toDouble(),
                        left: 0,
                        right: 0,
                        child: Opacity(
                          opacity: 0.2,
                          child: Transform(
                            transform: Matrix4.rotationZ(-0.087),
                            child: Container(height: 3, color: Colors.black),
                          ),
                        ),
                      );
                    }),
                    Text(
                      widget.minutes == 0 ? 'NO LIMIT!' : '${widget.minutes} MIN',
                      style: GoogleFonts.bangers(
                        fontSize: 52,
                        color: widget.minutes == 0
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF2563EB),
                        shadows: const [
                          Shadow(offset: Offset(3, 3), color: Colors.black),
                          Shadow(offset: Offset(4, 4), color: Color(0x4D000000)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12,
                  thumbShape: const LobbyComicThumbShape(),
                  activeTrackColor: const Color(0xFFFBBF24),
                  inactiveTrackColor: const Color(0xFFE5E7EB),
                  overlayShape: SliderComponentShape.noOverlay,
                ),
                child: Slider(
                  value: widget.minutes.toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 10,
                  onChanged: (v) => widget.onChange(v.round()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('NONE', style: GoogleFonts.bangers(fontSize: 18)),
                    Text('10 MIN', style: GoogleFonts.bangers(fontSize: 18)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -12,
          right: -12,
          child: AnimatedBuilder(
            animation: _zapRotation,
            builder: (context, _) => Transform.rotate(
              angle: _zapRotation.value,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 4),
                  boxShadow: const [
                    BoxShadow(offset: Offset(3, 3), color: Colors.black),
                  ],
                ),
                alignment: Alignment.center,
                child: Text('ZAP!', style: GoogleFonts.bangers(fontSize: 14)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class LobbyComicThumbShape extends SliderComponentShape {
  const LobbyComicThumbShape();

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
    canvas.drawCircle(center, 16, Paint()..color = const Color(0xFFEF4444));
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
