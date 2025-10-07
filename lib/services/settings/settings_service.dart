import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kThemeMode = 'theme_mode';             // 'system' | 'light' | 'dark'
  static const _kBaseCurrency = 'base_currency_code'; // 'USD' | 'EUR' | ...

  Future<void> setThemeMode(String mode) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kThemeMode, mode);
  }

  Future<String> getThemeMode() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kThemeMode) ?? 'system';
  }

  Future<void> setBaseCurrency(String code) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kBaseCurrency, code);
  }

  Future<String> getBaseCurrency() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kBaseCurrency) ?? 'USD';
  }
}
