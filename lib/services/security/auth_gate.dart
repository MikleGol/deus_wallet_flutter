import 'package:flutter/material.dart';
import '../../services/security/lock_state.dart' as appsec;
import 'unlock_screen.dart';

class AuthGate {
  static Future<bool> ensureUnlocked(BuildContext context) async {
    if (appsec.LockState().isUnlocked) {
      appsec.LockState().markUnlocked();
      return true;
    }
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const UnlockScreen()),
    );
    return ok == true;
  }
}
