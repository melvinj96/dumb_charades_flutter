import 'package:flutter/material.dart';

import '../../app/theme.dart';

class SlantedTitle extends StatelessWidget {
  const SlantedTitle({super.key, required this.text, this.badge});

  final String text;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          angle: -0.03,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: AppTheme.comicCard(),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.comicBlack,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            right: -8,
            top: -12,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppTheme.comicOrange,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: AppTheme.comicBlack, width: 2),
                ),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
