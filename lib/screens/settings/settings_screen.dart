import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/expense_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/ai_service.dart';
import '../../widgets/app_toast.dart';
import '../ai/ai_chat_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String body,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(context.tr('delete')),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _clearExpenses(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: context.trRead('confirmClearExpenses'),
      body: context.trRead('confirmClearExpensesBody'),
    );
    if (!ok || !context.mounted) return;
    try {
      await context.read<ExpenseProvider>().clearAllExpenses();
    } catch (_) {
      if (context.mounted) AppToast.error(context, context.tr('unexpectedError'));
      return;
    }
    if (context.mounted) AppToast.success(context, context.tr('expensesCleared'));
  }

  Future<void> _resetAll(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: context.trRead('confirmResetAll'),
      body: context.trRead('confirmResetAllBody'),
    );
    if (!ok || !context.mounted) return;
    try {
      await context.read<ExpenseProvider>().resetAllData();
    } catch (_) {
      if (context.mounted) AppToast.error(context, context.tr('unexpectedError'));
      return;
    }
    if (context.mounted) AppToast.success(context, context.tr('dataReset'));
  }

  Future<void> _clearAiConfig(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: context.trRead('confirmAiClear'),
      body: context.trRead('confirmAiClearBody'),
    );
    if (!ok || !context.mounted) return;
    try {
      await AiConfig.clear();
    } catch (_) {
      if (context.mounted) AppToast.error(context, context.tr('unexpectedError'));
      return;
    }
    if (context.mounted) AppToast.success(context, context.tr('aiConfigCleared'));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('configuration'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _SectionLabel(context.tr('theme')),
          Card(
            child: Column(
              children: [
                _ThemeOption(
                  icon: Icons.light_mode_rounded,
                  label: context.tr('light'),
                  selected: settings.themeMode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
                const Divider(height: 1),
                _ThemeOption(
                  icon: Icons.dark_mode_rounded,
                  label: context.tr('dark'),
                  selected: settings.themeMode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
                const Divider(height: 1),
                _ThemeOption(
                  icon: Icons.settings_suggest_rounded,
                  label: context.tr('system'),
                  selected: settings.themeMode == ThemeMode.system,
                  onTap: () => settings.setThemeMode(ThemeMode.system),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(context.tr('currency')),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < kCurrencies.length; i++) ...[
                  _CurrencyOptionTile(
                    option: kCurrencies[i],
                    selected: settings.currencyCode == kCurrencies[i].code,
                    onTap: () => settings.setCurrency(kCurrencies[i].code),
                  ),
                  if (i != kCurrencies.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(context.tr('language')),
          Card(
            child: Column(
              children: [
                _LanguageOptionTile(
                  flag: '🇪🇸',
                  label: context.tr('spanish'),
                  selected: settings.languageCode == 'es',
                  onTap: () => settings.setLanguage('es'),
                ),
                const Divider(height: 1),
                _LanguageOptionTile(
                  flag: '🇺🇸',
                  label: context.tr('english'),
                  selected: settings.languageCode == 'en',
                  onTap: () => settings.setLanguage('en'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(context.tr('aiSection')),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: Text(context.tr('aiAssistant')),
              subtitle: Text(context.tr('aiAssistantDesc')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => AiChatScreen.open(context),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(context.tr('data')),
          Card(
            child: Column(
              children: [
                _DangerTile(
                  icon: Icons.delete_sweep_rounded,
                  label: context.tr('clearExpenses'),
                  subtitle: context.tr('clearExpensesDesc'),
                  onTap: () => _clearExpenses(context),
                ),
                const Divider(height: 1),
                _DangerTile(
                  icon: Icons.restart_alt_rounded,
                  label: context.tr('resetAll'),
                  subtitle: context.tr('resetAllDesc'),
                  onTap: () => _resetAll(context),
                ),
                const Divider(height: 1),
                _DangerTile(
                  icon: Icons.key_off_rounded,
                  label: context.tr('aiClearConfig'),
                  subtitle: context.tr('aiClearConfigDesc'),
                  onTap: () => _clearAiConfig(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _DangerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  const _DangerTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return ListTile(
      leading: Icon(icon, color: error),
      title: Text(label, style: TextStyle(color: error)),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: selected
          ? Icon(
              Icons.check_circle_rounded,
              color: Theme.of(context).colorScheme.primary,
            )
          : const Icon(
              Icons.radio_button_unchecked_rounded,
              color: Colors.grey,
            ),
      onTap: onTap,
    );
  }
}

class _CurrencyOptionTile extends StatelessWidget {
  final CurrencyOption option;
  final bool selected;
  final VoidCallback onTap;
  const _CurrencyOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: 0.12),
        child: Text(
          option.symbol,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(option.labelKey),
      subtitle: Text(option.code),
      trailing: selected
          ? Icon(
              Icons.check_circle_rounded,
              color: Theme.of(context).colorScheme.primary,
            )
          : const Icon(
              Icons.radio_button_unchecked_rounded,
              color: Colors.grey,
            ),
      onTap: onTap,
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  final String flag;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LanguageOptionTile({
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 22)),
      title: Text(label),
      trailing: selected
          ? Icon(
              Icons.check_circle_rounded,
              color: Theme.of(context).colorScheme.primary,
            )
          : const Icon(
              Icons.radio_button_unchecked_rounded,
              color: Colors.grey,
            ),
      onTap: onTap,
    );
  }
}
