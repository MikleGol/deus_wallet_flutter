// lib/services/security/app_guard.dart
import 'package:flutter/material.dart';
import 'lock_state.dart' as appsec;

/// Ловим lifecycle и лочим кошелёк при сворачивании.
/// FLAG_SECURE теперь ставится нативно в MainActivity (см. ниже).
class AppGuard with WidgetsBindingObserver {
  static final AppGuard _i = AppGuard._();
  factory AppGuard() => _i;
  AppGuard._();

  bool _inited = false;

  Future<void> init() async {
    if (_inited) return;
    WidgetsBinding.instance.addObserver(this);
    _inited = true;
  }

  Future<void> dispose() async {
    if (!_inited) return;
    WidgetsBinding.instance.removeObserver(this);
    _inited = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      appsec.LockState().lockNow();
    }
  }
}
