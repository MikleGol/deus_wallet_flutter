import 'package:flutter/material.dart';
import 'onboarding_create_seed_screen.dart';
import 'onboarding_import_screen.dart';

class OnboardingChooseScreen extends StatelessWidget {
  const OnboardingChooseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up your wallet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OnboardingCreateSeedScreen()),
                  );
                },
                label: const Text('Create new wallet'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.download),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OnboardingImportScreen()),
                  );
                },
                label: const Text('Import existing wallet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
