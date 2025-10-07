import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bip39/bip39.dart' as bip39;

import '../../services/secure_store.dart';
import '../../app_root.dart';

class OnboardingCreateSeedScreen extends StatefulWidget {
  const OnboardingCreateSeedScreen({super.key});

  @override
  State<OnboardingCreateSeedScreen> createState() => _OnboardingCreateSeedScreenState();
}

class _OnboardingCreateSeedScreenState extends State<OnboardingCreateSeedScreen> {
  late final String _mnemonic;
  bool _confirmed = false;
  bool _saving = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    _mnemonic = bip39.generateMnemonic(); // 12 слов по умолчанию
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _mnemonic));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seed copied')));
  }

  Future<void> _continue() async {
    setState(() { _saving = true; _err = null; });
    try {
      // сохраняем СИД только после подтверждения
      await SecureStore().saveSeed(_mnemonic);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppRoot()),
            (r) => false,
      );
    } catch (e) {
      setState(() { _err = e.toString(); });
    } finally {
      if (mounted) setState(() { _saving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = _mnemonic.split(' ');

    return Scaffold(
      appBar: AppBar(title: const Text('Backup your seed')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Write these 12 words in order. Keep them offline and never share.'),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (int i = 0; i < words.length; i++)
                      Chip(label: Text('${i + 1}. ${words[i]}')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _copy,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _confirmed,
                    onChanged: (v) => setState(() => _confirmed = v ?? false),
                    title: const Text('I have written down my seed phrase'),
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: (_confirmed && !_saving) ? _continue : null,
                child: Text(_saving ? 'Saving...' : 'Continue'),
              ),
            ),
            if (_err != null) Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_err!, style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
