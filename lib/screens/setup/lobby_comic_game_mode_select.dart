import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/game_mode.dart';

/// Comic-style cards for picking a single [GameMode].
class LobbyComicGameModeSelect extends StatelessWidget {
  const LobbyComicGameModeSelect({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final GameMode selected;
  final ValueChanged<GameMode> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _modeCard(GameMode.oneVsOne),
          const SizedBox(height: 16),
          _modeCard(GameMode.rolling),
        ],
      ),
    );
  }

  Widget _modeCard(GameMode mode) {
    final isSelected = selected == mode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelect(mode),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF7CC) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black, width: isSelected ? 6 : 5),
            boxShadow: [
              BoxShadow(
                offset: isSelected ? const Offset(6, 6) : const Offset(4, 4),
                color: Colors.black,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      mode.lobbyLabel,
                      style: GoogleFonts.bangers(
                        fontSize: 26,
                        color: isSelected
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF374151),
                        shadows: const [
                          Shadow(offset: Offset(2, 2), color: Color(0x22000000)),
                        ],
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 32),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                mode.description,
                style: GoogleFonts.bangers(
                  fontSize: 15,
                  height: 1.2,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
