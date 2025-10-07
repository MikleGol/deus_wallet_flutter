import 'package:flutter/material.dart';
import 'package:bip39/bip39.dart' as bip39;

import '../../services/secure_store.dart';
import '../../app_root.dart';

class OnboardingImportScreen extends StatefulWidget {
  const OnboardingImportScreen({super.key});

  @override
  State<OnboardingImportScreen> createState() => _OnboardingImportScreenState();
}

class _OnboardingImportScreenState extends State<OnboardingImportScreen> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _err;

  Future<void> _import() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final words =
          _ctrl.text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      if (words.isEmpty) {
        throw Exception('Enter your seed phrase');
      }
      if (!bip39.validateMnemonic(words)) {
        throw Exception('Invalid seed phrase');
      }

      await SecureStore().saveSeed(words);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppRoot()),
        (r) => false,
      );
    } catch (e) {
      setState(() {
        _err = e.toString();
      });
    } finally {
      if (mounted)
        setState(() {
          _busy = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import wallet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _ctrl,
              minLines: 3,
              maxLines: 5,
              textAlign: TextAlign.left,
              decoration: const InputDecoration(
                labelText: 'Seed phrase (12/24 words)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.check),
                onPressed: _busy ? null : _import,
                label: Text(_busy ? 'Importing...' : 'Import'),
              ),
            ),
            if (_err != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_err!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
