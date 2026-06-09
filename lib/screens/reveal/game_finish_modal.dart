import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/game_constants.dart';
import 'reveal_comic_action_button.dart';

class PodiumTeam {
  const PodiumTeam({
    required this.name,
    required this.score,
    required this.teamIndex,
    required this.color,
  });

  final String name;
  final int score;
  final int teamIndex;
  final Color color;
}

class PodiumRankGroup {
  const PodiumRankGroup({
    required this.rank,
    required this.teams,
  });

  final int rank;
  final List<PodiumTeam> teams;
}

List<PodiumRankGroup> computePodiumGroups({
  required List<String> teamNames,
  required List<int> scores,
}) {
  final entries = List.generate(teamNames.length, (i) {
    return PodiumTeam(
      name: teamNames[i],
      score: scores[i],
      teamIndex: i,
      color: GameConstants.teamColors[i % GameConstants.teamColors.length],
    );
  })..sort((a, b) => b.score.compareTo(a.score));

  final groups = <PodiumRankGroup>[];
  var index = 0;
  var rank = 1;

  while (index < entries.length && groups.length < 3) {
    final score = entries[index].score;
    final tied = <PodiumTeam>[];
    while (index < entries.length && entries[index].score == score) {
      tied.add(entries[index]);
      index++;
    }
    groups.add(PodiumRankGroup(rank: rank, teams: tied));
    rank += tied.length;
  }

  return groups;
}

String _rankLabel(int rank) {
  switch (rank) {
    case 1:
      return '1ST';
    case 2:
      return '2ND';
    case 3:
      return '3RD';
    default:
      return '${rank}TH';
  }
}

class GameFinishModal extends StatelessWidget {
  const GameFinishModal({
    super.key,
    required this.teamNames,
    required this.scores,
    required this.shineController,
  });

  final List<String> teamNames;
  final List<int> scores;
  final AnimationController shineController;

  @override
  Widget build(BuildContext context) {
    final groups = computePodiumGroups(teamNames: teamNames, scores: scores);
    final first = groups.isNotEmpty ? groups[0] : null;
    final second = groups.length > 1 ? groups[1] : null;
    final third = groups.length > 2 ? groups[2] : null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.black, width: 8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'GAME OVER!',
              textAlign: TextAlign.center,
              style: GoogleFonts.bangers(
                fontSize: 36,
                color: const Color(0xFFDC2626),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'FINAL STANDINGS',
              textAlign: TextAlign.center,
              style: GoogleFonts.bangers(
                fontSize: 22,
                color: const Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PodiumSlot(
                  group: second,
                  pedestalHeight: 80,
                  pedestalColor: const Color(0xFFC0C0C0),
                  width: 96,
                ),
                const SizedBox(width: 10),
                _PodiumSlot(
                  group: first,
                  pedestalHeight: 100,
                  pedestalColor: const Color(0xFFFACC15),
                  width: 110,
                  isCenter: true,
                ),
                const SizedBox(width: 10),
                _PodiumSlot(
                  group: third,
                  pedestalHeight: 56,
                  pedestalColor: const Color(0xFFCD7F32),
                  width: 96,
                ),
              ],
            ),
            const SizedBox(height: 20),
            RevealComicActionButton(
              label: 'CLOSE',
              color: const Color(0xFF22C55E),
              showShine: true,
              shineController: shineController,
              onTap: () {
                Navigator.of(context).pop();
                context.go('/home');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PodiumSlot extends StatelessWidget {
  const _PodiumSlot({
    required this.group,
    required this.pedestalHeight,
    required this.pedestalColor,
    required this.width,
    this.isCenter = false,
  });

  static const double slotHeight = 240;

  final PodiumRankGroup? group;
  final double pedestalHeight;
  final Color pedestalColor;
  final double width;
  final bool isCenter;

  @override
  Widget build(BuildContext context) {
    if (group == null) {
      return SizedBox(width: width, height: slotHeight);
    }

    final teamCount = group!.teams.length;
    final compact = teamCount > 1;

    return SizedBox(
      width: width,
      height: slotHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (final team in group!.teams)
                          _buildTeamBadge(team, compact: compact),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _rankLabel(group!.rank),
            textAlign: TextAlign.center,
            style: GoogleFonts.bangers(
              fontSize: isCenter ? 20 : 16,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: pedestalHeight,
            decoration: BoxDecoration(
              color: pedestalColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              border: Border.all(color: Colors.black, width: 4),
              boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  group!.teams.length == 1
                      ? '${group!.teams.first.score}'
                      : '${group!.teams.first.score} PTS',
                  style: GoogleFonts.bangers(
                    fontSize: isCenter ? 24 : 18,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamBadge(PodiumTeam team, {required bool compact}) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 3 : 4),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 4 : 6,
          vertical: compact ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: team.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: team.color, width: compact ? 2 : 3),
        ),
        child: Text(
          team.name,
          textAlign: TextAlign.center,
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.bangers(
            fontSize: compact ? 11 : 12,
            height: 1.05,
            color: team.color,
          ),
        ),
      ),
    );
  }
}

void showGameFinishModal({
  required BuildContext context,
  required List<String> teamNames,
  required List<int> scores,
  required AnimationController shineController,
}) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => GameFinishModal(
      teamNames: teamNames,
      scores: scores,
      shineController: shineController,
    ),
  );
}
