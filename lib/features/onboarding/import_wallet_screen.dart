import 'package:flutter/material.dart';
import '../../services/mnemonic_service.dart';
import '../../services/secure_store.dart';
import '../wallet/wallet_home_screen.dart';

class ImportWalletScreen extends StatefulWidget {
  const ImportWalletScreen({super.key});

  @override
  State<ImportWalletScreen> createState() => _ImportWalletScreenState();
}

class _ImportWalletScreenState extends State<ImportWalletScreen> {
  final _controller = TextEditingController();
  final _svc = MnemonicService();
  String? _error;

  Future<void> _import() async {
    final m = _controller.text.trim().toLowerCase();
    if (!_svc.validate(m)) {
      setState(() => _error = 'Invalid seed phrase');
      return;
    }
    await SecureStore().saveSeed(m);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WalletHomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import Wallet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Seed phrase',
                hintText: '12 or 24 words',
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _import,
              child: const Text('Import'),
            ),
          ],
        ),
      ),
    );
  }
}
