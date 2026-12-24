import 'package:flutter/material.dart';

import '../widgets/style.dart';

/// Dedicated UI-04 state. Uses the loading treatment visible in the Figma
/// recommendation-state example while the separate loading-frame context is
/// unavailable through Figma MCP.
class AiRecommendationLoadingScreen extends StatelessWidget {
  const AiRecommendationLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Find My Treat',
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: rose),
            const SizedBox(height: 18),
            Text('Finding a lovely catalogue match...', style: heading(17)),
            const SizedBox(height: 8),
            const Text(
              'Checking available bakery products for your occasion and budget.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ],
        ),
      ),
    ),
  );
}
