import 'package:flutter/material.dart';

import '../widgets/style.dart';
import 'checkout_logic.dart';

/// Order confirmation (UI-10).
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Order received',
      action: PrimaryButton(
        'Back to home',
        onPressed: () => Navigator.maybePop(context),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: rose, size: 72),
            const SizedBox(height: 16),
            const Text('Your order reference'),
            Text(reference, style: heading(24)),
          ],
        ),
      ),
    );
  }
}

/// Help and policy (UI-13).
class HelpPolicyScreen extends StatelessWidget {
  const HelpPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'Help and Policy',
      showBack: true,
      child: Padding(padding: EdgeInsets.all(20), child: Text(policyText)),
    );
  }
}
