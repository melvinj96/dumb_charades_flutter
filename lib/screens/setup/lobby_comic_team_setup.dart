import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/game_constants.dart';

/// Team count picker and renameable team name fields.
class LobbyComicTeamSetup extends StatelessWidget {
  const LobbyComicTeamSetup({
    super.key,
    required this.teamCount,
    required this.teamNames,
    required this.onTeamCountChanged,
    required this.onTeamNameChanged,
  });

  final int teamCount;
  final List<String> teamNames;
  final ValueChanged<int> onTeamCountChanged;
  final void Function(int index, String name) onTeamNameChanged;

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
          Text(
            'HOW MANY TEAMS?',
            textAlign: TextAlign.center,
            style: GoogleFonts.bangers(
              fontSize: 22,
              color: const Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(
              GameConstants.maxTeams - GameConstants.minTeams + 1,
              (i) {
                final count = i + GameConstants.minTeams;
                final isSelected = teamCount == count;
                final isLast =
                    i == GameConstants.maxTeams - GameConstants.minTeams;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: isLast ? 0 : 8),
                    child: _TeamCountChip(
                      count: count,
                      isSelected: isSelected,
                      onTap: () => onTeamCountChanged(count),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'TEAM NAMES',
            textAlign: TextAlign.center,
            style: GoogleFonts.bangers(
              fontSize: 22,
              color: const Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(teamCount, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TeamNameField(
                index: i,
                name: teamNames[i],
                color: GameConstants.teamColors[i % GameConstants.teamColors.length],
                onChanged: (value) => onTeamNameChanged(i, value),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TeamCountChip extends StatefulWidget {
  const _TeamCountChip({
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_TeamCountChip> createState() => _TeamCountChipState();
}

class _TeamCountChipState extends State<_TeamCountChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(_pressed ? 1 : 0, _pressed ? 1 : 0, 0),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: widget.isSelected ? const Color(0xFFFACC15) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: widget.isSelected ? 6 : 4),
          boxShadow: _pressed
              ? const [BoxShadow(offset: Offset(1, 1), color: Colors.black)]
              : const [BoxShadow(offset: Offset(3, 3), color: Colors.black)],
        ),
        child: Column(
          children: [
            Text(
              '${widget.count}',
              style: GoogleFonts.bangers(
                fontSize: 32,
                color: widget.isSelected
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF374151),
              ),
            ),
            Text(
              widget.count == 1 ? 'TEAM' : 'TEAMS',
              style: GoogleFonts.bangers(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamNameField extends StatefulWidget {
  const _TeamNameField({
    required this.index,
    required this.name,
    required this.color,
    required this.onChanged,
  });

  final int index;
  final String name;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  State<_TeamNameField> createState() => _TeamNameFieldState();
}

class _TeamNameFieldState extends State<_TeamNameField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name);
  }

  @override
  void didUpdateWidget(_TeamNameField old) {
    super.didUpdateWidget(old);
    if (widget.name != old.name && widget.name != _controller.text) {
      _controller.text = widget.name;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 3),
            boxShadow: const [BoxShadow(offset: Offset(2, 2), color: Colors.black)],
          ),
          alignment: Alignment.center,
          child: Text(
            '${widget.index + 1}',
            style: GoogleFonts.bangers(fontSize: 18, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _controller,
            onChanged: widget.onChanged,
            style: GoogleFonts.bangers(fontSize: 20),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.black, width: 4),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.black, width: 4),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
