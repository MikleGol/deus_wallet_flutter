import 'package:flutter/material.dart';
import '../../services/secure_store.dart';
import '../../services/mnemonic_service.dart';
import '../../app_root.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingStartScreenState();
}

class _OnboardingStartScreenState extends State<OnboardingScreen> {
  final _importCtrl = TextEditingController();
  bool _busy = false;
  String? _err;

  Future<void> _createNew() async {
    setState(() { _busy = true; _err = null; });
    try {
      final mnemonic = MnemonicService().generate();
      await SecureStore().saveSeed(mnemonic);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppRoot()),
            (r) => false,
      );
    } catch (e) {
      setState(() { _err = e.toString(); });
    } finally { setState(() { _busy = false; }); }
  }

  Future<void> _import() async {
    setState(() { _busy = true; _err = null; });
    try {
      final words = _importCtrl.text.trim();
      if (words.isEmpty) throw Exception('Enter your seed phrase');
      await SecureStore().saveSeed(words);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppRoot()),
            (r) => false,
      );
    } catch (e) {
      setState(() { _err = e.toString(); });
    } finally { setState(() { _busy = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FilledButton(
              onPressed: _busy ? null : _createNew,
              child: Text(_busy ? 'Please wait...' : 'Create new wallet'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _importCtrl,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Import seed phrase (12/24 words)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _busy ? null : _import,
              child: const Text('Import'),
            ),
            if (_err != null) Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_err!, style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
