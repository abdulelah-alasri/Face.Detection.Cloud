import 'package:flutter/material.dart';

import '../../core/services/liveness_cooldown_service.dart';

class LivenessCooldownWidget extends StatelessWidget {
  const LivenessCooldownWidget({
    super.key,
    required this.cooldownState,
    required this.titleText,
    required this.descriptionText,
    required this.remainingWaitTimeText,
    required this.backText,
    required this.isDarkMode,
  });

  final LivenessCooldownState cooldownState;
  final String titleText;
  final String descriptionText;
  final String remainingWaitTimeText;
  final String backText;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final rem = cooldownState.remaining;
    final mm = rem.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = rem.inSeconds.remainder(60).toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(title: Text(backText)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(titleText, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(descriptionText, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text('$remainingWaitTimeText: $mm:$ss'),
            ],
          ),
        ),
      ),
    );
  }
}
