import 'package:flutter/material.dart';

import '../widgets/style.dart';

/// UI-05 fallback state with retry and catalogue actions.
class AiRecommendationErrorScreen extends StatelessWidget {
  const AiRecommendationErrorScreen({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onBrowseCatalogue,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBrowseCatalogue;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Find My Treat',
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: pink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cake_outlined, size: 56, color: rose),
              const SizedBox(height: 14),
              Text(
                'Recommendations are temporarily unavailable',
                textAlign: TextAlign.center,
                style: heading(18),
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: onRetry,
                    child: const Text('Try Again'),
                  ),
                  FilledButton(
                    onPressed: onBrowseCatalogue,
                    child: const Text('Browse Catalogue'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
