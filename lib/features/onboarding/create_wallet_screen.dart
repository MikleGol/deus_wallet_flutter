import 'package:flutter/material.dart';
import '../../services/mnemonic_service.dart';
import '../../services/secure_store.dart';
import '../wallet/wallet_home_screen.dart';

class CreateWalletScreen extends StatefulWidget {
  const CreateWalletScreen({super.key});

  @override
  State<CreateWalletScreen> createState() => _CreateWalletScreenState();
}

class _CreateWalletScreenState extends State<CreateWalletScreen> {
  final _svc = MnemonicService();
  late String _mnemonic;

  @override
  void initState() {
    super.initState();
    _mnemonic = _svc.generate();
  }

  Future<void> _confirmSaved() async {
    await SecureStore().saveSeed(_mnemonic);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WalletHomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = _mnemonic.split(' ');
    return Scaffold(
      appBar: AppBar(title: const Text('Create Wallet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Write down your seed phrase in order:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                for (int i = 0; i < words.length; i++)
                  Chip(label: Text('${i+1}. ${words[i]}')),
              ],
            ),
            const Spacer(),
            const Text('Keep it offline. Anyone with these words can spend your funds.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _confirmSaved,
              child: const Text('I have saved it'),
            ),
          ],
        ),
      ),
    );
  }
}
