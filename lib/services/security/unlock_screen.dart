import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../services/security/pin_service.dart';
import '../../services/security/lock_state.dart' as appsec;

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final _pin = TextEditingController();
  bool _busy = false;
  String? _err;
  final _la = LocalAuthentication();

  Future<void> _tryBiometric() async {
    try {
      final can = await _la.canCheckBiometrics && await _la.isDeviceSupported();
      if (!can) return;
      final ok = await _la.authenticate(
        localizedReason: 'Разблокировать кошелёк',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (ok) {
        appsec.LockState().markUnlocked();
        if (!mounted) return;
        Navigator.pop(context, true);
      }
    } catch (_) {}
  }

  Future<void> _tryPin() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final has = await PinService().hasPin();
      if (!has) throw Exception('PIN не задан. Сначала установите PIN.');
      final ok = await PinService().verifyPin(_pin.text.trim());
      if (!ok) throw Exception('Неверный PIN');
      appsec.LockState().markUnlocked();
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _err = e.toString();
      });
    } finally {
      setState(() {
        _busy = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Authorization')),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'PIN',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(16),
                    ),
                  ),
                  prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: 36),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilledButton(
                  onPressed: _busy ? null : _tryPin,
                  child: Text(
                    _busy ? 'Checking...' : 'Unlock',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _tryBiometric,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text(
                    'Touch ID',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            if (_err != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_err!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
