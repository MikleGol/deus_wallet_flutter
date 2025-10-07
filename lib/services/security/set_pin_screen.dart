import 'package:flutter/material.dart';
import '../../services/security/pin_service.dart';

class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});
  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _busy = false;
  String? _err;

  Future<void> _save() async {
    setState(() { _busy = true; _err = null; });
    try {
      final a = _p1.text.trim();
      final b = _p2.text.trim();
      if (a.length < 4) throw Exception('PIN должен быть ≥ 4 цифр');
      if (a != b) throw Exception('PIN не совпадает');
      await PinService().setPin(a);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() { _err = e.toString(); });
    } finally {
      setState(() { _busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set PIN')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _p1,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Введите PIN', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _p2,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Повторите PIN', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(_busy ? 'Сохраняю...' : 'Сохранить'),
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
