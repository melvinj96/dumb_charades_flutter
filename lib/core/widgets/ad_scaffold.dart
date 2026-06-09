import 'package:flutter/material.dart';

import '../../services/premium_service.dart';
import 'ad_banner_widget.dart';

/// Scaffold wrapper that pins an adaptive banner ad to the bottom.
///
/// The banner is removed reactively when the user unlocks premium, so a
/// mid-session purchase clears ads without restarting the app.
class AdScaffold extends StatelessWidget {
  const AdScaffold({
    super.key,
    this.backgroundColor,
    required this.body,
  });

  final Color? backgroundColor;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: body,
      bottomNavigationBar: ListenableBuilder(
        listenable: PremiumService.instance,
        builder: (context, _) {
          if (PremiumService.instance.isPremium) {
            return const SizedBox.shrink();
          }
          return const AdBannerWidget();
        },
      ),
    );
  }
}
