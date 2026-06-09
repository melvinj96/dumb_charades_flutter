import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/constants/game_constants.dart';

class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    this.networkUrl,
    this.height = 280,
  });

  final String? networkUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: AppTheme.comicCard(),
      clipBehavior: Clip.antiAlias,
      child: networkUrl != null
          ? Image.network(
              networkUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallback(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
            )
          : _fallback(),
    );
  }

  Widget _fallback() {
    return Image.asset(
      GameConstants.fallbackPosterAsset,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Center(
        child: Icon(Icons.movie, size: 80, color: AppTheme.comicPurple),
      ),
    );
  }
}
