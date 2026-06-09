import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HowToStepCard extends StatelessWidget {
  const HowToStepCard({
    super.key,
    required this.number,
    required this.text,
    required this.accentColor,
    this.emoji,
  });

  final int number;
  final String text;
  final Color accentColor;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 4),
        boxShadow: const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: const [BoxShadow(offset: Offset(2, 2), color: Colors.black)],
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: GoogleFonts.bangers(
                fontSize: 22,
                color: Colors.white,
                height: 1,
                shadows: const [Shadow(offset: Offset(1, 1), color: Colors.black)],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                style: GoogleFonts.bangers(
                  fontSize: 18,
                  height: 1.15,
                  shadows: const [Shadow(offset: Offset(1, 1), color: Color(0x33000000))],
                ),
              ),
            ),
          ),
          if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 26)),
        ],
      ),
    );
  }
}
