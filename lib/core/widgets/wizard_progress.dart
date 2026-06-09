import 'package:flutter/material.dart';

import '../../app/theme.dart';

class WizardProgress extends StatelessWidget {
  const WizardProgress({super.key, required this.currentStep, this.totalSteps = 4});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (i) {
        final active = i <= currentStep;
        return Container(
          width: 12,
          height: 12,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppTheme.comicBlack : Colors.white.withValues(alpha: 0.5),
            border: Border.all(color: AppTheme.comicBlack, width: 2),
          ),
        );
      }),
    );
  }
}
