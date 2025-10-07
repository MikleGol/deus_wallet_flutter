import 'package:flutter/foundation.dart';

class LockState extends ChangeNotifier {
  static final LockState _i = LockState._();
  factory LockState() => _i;
  LockState._();

  DateTime? _unlockedAt;
  int timeoutSeconds = 120; // таймаут бездействия (сек)

  bool get isUnlocked {
    if (_unlockedAt == null) return false;
    return DateTime.now().difference(_unlockedAt!).inSeconds < timeoutSeconds;
  }

  void markUnlocked() {
    _unlockedAt = DateTime.now();
    notifyListeners();
  }

  void lockNow() {
    _unlockedAt = null;
    notifyListeners();
  }
}
