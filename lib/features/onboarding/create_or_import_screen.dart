import 'package:flutter/material.dart';
import 'create_wallet_screen.dart';
import 'import_wallet_screen.dart';

class CreateOrImportScreen extends StatelessWidget {
  const CreateOrImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Get Started')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: const Text('Create new wallet'),
              subtitle: const Text('Generate a seed phrase on this device'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateWalletScreen()),
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Import existing wallet'),
              subtitle: const Text('Enter your 12/24-word seed phrase'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ImportWalletScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
