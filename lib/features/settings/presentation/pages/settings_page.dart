import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/settings/color_settings_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/settings_provider.dart';

/// Página de configurações do aplicativo
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        centerTitle: true,
      ),
      body: settingsAsync.when(
        data: (settings) => ListView(
          children: [
            _buildSectionHeader(context, l10n.settingsGeneral),
            _buildDateFormatTile(context, ref, l10n, settings.dateFormat),
            _buildAnimationSpeedTile(context, ref, l10n, settings.animationSpeed),
            _buildHapticFeedbackTile(context, ref, l10n, settings.hapticFeedbackEnabled),
            _buildLanguageTile(context, ref, l10n, settings.languageCode),

            const Divider(),

            _buildSectionHeader(context, l10n.settingsAppearance),
            _buildColorSettingsTile(context, l10n),

            const Divider(),

            _buildSectionHeader(context, l10n.settingsAbout),
            _buildVersionTile(context, l10n),
            _buildLicensesTile(context, l10n),

            const Divider(),

            _buildResetTile(context, ref, l10n),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildDateFormatTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String currentFormat,
  ) {
    return ListTile(
      leading: const Icon(Icons.calendar_today),
      title: Text(l10n.settingsDateFormat),
      subtitle: Text(currentFormat),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showDateFormatDialog(context, ref, l10n, currentFormat),
    );
  }

  Widget _buildAnimationSpeedTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String currentSpeed,
  ) {
    String speedLabel;
    switch (currentSpeed) {
      case 'slow':
        speedLabel = l10n.settingsAnimationSpeedSlow;
        break;
      case 'fast':
        speedLabel = l10n.settingsAnimationSpeedFast;
        break;
      default:
        speedLabel = l10n.settingsAnimationSpeedNormal;
    }

    return ListTile(
      leading: const Icon(Icons.speed),
      title: Text(l10n.settingsAnimationSpeed),
      subtitle: Text(speedLabel),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showAnimationSpeedDialog(context, ref, l10n, currentSpeed),
    );
  }

  Widget _buildHapticFeedbackTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool enabled,
  ) {
    return SwitchListTile(
      secondary: const Icon(Icons.vibration),
      title: Text(l10n.settingsHapticFeedback),
      value: enabled,
      onChanged: (value) {
        ref.read(settingsNotifierProvider.notifier).updateHapticFeedback(value);
      },
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final languageLabel = languageCode == 'pt'
        ? l10n.settingsLanguagePortuguese
        : l10n.settingsLanguageEnglish;

    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(l10n.settingsLanguage),
      subtitle: Text(languageLabel),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showLanguageDialog(context, ref, l10n, languageCode),
    );
  }

  Widget _buildColorSettingsTile(BuildContext context, AppLocalizations l10n) {
    return ListTile(
      leading: const Icon(Icons.palette),
      title: const Text('Personalização de Cores'),
      subtitle: const Text('Ajustar cores do tema'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const ColorSettingsPage(),
          ),
        );
      },
    );
  }

  Widget _buildVersionTile(BuildContext context, AppLocalizations l10n) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? '1.0.0';
        return ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.settingsVersion),
          subtitle: Text(version),
        );
      },
    );
  }

  Widget _buildLicensesTile(BuildContext context, AppLocalizations l10n) {
    return ListTile(
      leading: const Icon(Icons.article_outlined),
      title: Text(l10n.settingsLicenses),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        showLicensePage(
          context: context,
          applicationName: 'Mensure o Tempo',
          applicationVersion: '1.0.0',
        );
      },
    );
  }

  Widget _buildResetTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    return ListTile(
      leading: const Icon(Icons.restore, color: Colors.red),
      title: Text(
        l10n.settingsResetSettings,
        style: const TextStyle(color: Colors.red),
      ),
      onTap: () => _showResetConfirmDialog(context, ref, l10n),
    );
  }

  void _showDateFormatDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String currentFormat,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsDateFormat),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(l10n.settingsDateFormatDDMMYYYY),
              value: 'DD/MM/YYYY',
              groupValue: currentFormat,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateDateFormat(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: Text(l10n.settingsDateFormatMMDDYYYY),
              value: 'MM/DD/YYYY',
              groupValue: currentFormat,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateDateFormat(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAnimationSpeedDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String currentSpeed,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsAnimationSpeed),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(l10n.settingsAnimationSpeedSlow),
              value: 'slow',
              groupValue: currentSpeed,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateAnimationSpeed(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: Text(l10n.settingsAnimationSpeedNormal),
              value: 'normal',
              groupValue: currentSpeed,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateAnimationSpeed(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: Text(l10n.settingsAnimationSpeedFast),
              value: 'fast',
              groupValue: currentSpeed,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateAnimationSpeed(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String currentLanguage,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsLanguage),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(l10n.settingsLanguagePortuguese),
              value: 'pt',
              groupValue: currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateLanguage(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: Text(l10n.settingsLanguageEnglish),
              value: 'en',
              groupValue: currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsNotifierProvider.notifier).updateLanguage(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showResetConfirmDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsResetConfirmTitle),
        content: Text(l10n.settingsResetConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.settingsResetConfirmCancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(settingsNotifierProvider.notifier).resetToDefaults();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text(l10n.settingsResetConfirmReset),
          ),
        ],
      ),
    );
  }
}
