import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeComicText extends StatelessWidget {
  const HomeComicText({
    super.key,
    required this.text,
    required this.color,
    this.fontSize = 56,
  });

  final String text;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.bangers(
        fontSize: fontSize,
        color: color,
        height: 1,
        shadows: const [
          Shadow(offset: Offset(3, 3), color: Colors.black),
          Shadow(offset: Offset(5, 5), color: Color(0x4D000000)),
        ],
      ),
    );
  }
}
