import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/base_currency.dart';
import 'settings_service.dart';

class AppSettings {
  final ThemeMode themeMode;
  final BaseCurrency baseCurrency;

  const AppSettings({
    required this.themeMode,
    required this.baseCurrency,
  });

  AppSettings copyWith({ThemeMode? themeMode, BaseCurrency? baseCurrency}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      baseCurrency: baseCurrency ?? this.baseCurrency,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  final SettingsService _svc;

  SettingsNotifier(this._svc)
      : super(const AppSettings(themeMode: ThemeMode.system, baseCurrency: BaseCurrency('USD', '\$'))) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final savedMode = await _svc.getThemeMode();
    final savedCurrency = await _svc.getBaseCurrency();
    state = AppSettings(
      themeMode: _parseMode(savedMode),
      baseCurrency: BaseCurrencies.byCode(savedCurrency),
    );
  }

  static ThemeMode _parseMode(String s) {
    switch (s) {
      case 'light': return ThemeMode.light;
      case 'dark':  return ThemeMode.dark;
      default:      return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _svc.setThemeMode(_modeToStr(mode));
  }

  Future<void> setBaseCurrency(BaseCurrency c) async {
    state = state.copyWith(baseCurrency: c);
    await _svc.setBaseCurrency(c.code);
  }

  String _modeToStr(ThemeMode m) {
    switch (m) {
      case ThemeMode.light: return 'light';
      case ThemeMode.dark:  return 'dark';
      case ThemeMode.system:
      default:              return 'system';
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
      (ref) => SettingsNotifier(SettingsService()),
);
