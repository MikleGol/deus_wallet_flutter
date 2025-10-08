import 'package:deus_wallet_flutter/features/onboarding/onboarding_welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/secure_store.dart';
import '../../services/settings/settings_provider.dart';
import '../../models/base_currency.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const _SectionHeader('Appearance'),
          Card(
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  groupValue: settings.themeMode,
                  title: const Text('System'),
                  onChanged: (v) => notifier.setThemeMode(v ?? ThemeMode.system),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  groupValue: settings.themeMode,
                  title: const Text('Light'),
                  onChanged: (v) => notifier.setThemeMode(v ?? ThemeMode.light),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  groupValue: settings.themeMode,
                  title: const Text('Dark'),
                  onChanged: (v) => notifier.setThemeMode(v ?? ThemeMode.dark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _SectionHeader('Base currency'),
          Card(
            child: Column(
              children: BaseCurrencies.list.map((c) {
                final selected = settings.baseCurrency.code == c.code;
                return RadioListTile<String>(
                  value: c.code,
                  groupValue: settings.baseCurrency.code,
                  title: Row(
                    children: [
                      Text('${c.code}'),
                      const SizedBox(width: 8),
                      Text(c.symbol, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  onChanged: (_) => notifier.setBaseCurrency(c),
                  secondary: selected ? const Icon(Icons.check_circle, color: Colors.green) : null,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          const _SectionHeader('About'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About / Licenses'),
              subtitle: const Text('App info & licenses'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Deus Wallet',
                applicationVersion: '0.1.0',
                applicationLegalese: '© Your Company',
              ),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Wipe wallet'),
              subtitle: const Text('Remove local seed and reset app'),
              onTap: () async {
                await SecureStore().wipe();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const OnboardingWelcomeScreen()),
                      (r) => false,
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6, top: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
