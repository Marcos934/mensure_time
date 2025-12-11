import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../onboarding/data/user_providers.dart';

/// Página principal do Grid Líquido
class GridPage extends ConsumerWidget {
  const GridPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final userAsync = ref.watch(userNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gridTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // TODO: Implementar tela de configurações
            },
            tooltip: l10n.gridSettings,
          ),
        ],
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return Center(
              child: Text(l10n.errorLoadingData),
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${l10n.gridHello}, ${user.name}!',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 24),
                Text(
                  '${l10n.gridAge}: ${l10n.ageYears(user.currentAge)}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  '${l10n.gridLifeExpectancy}: ${l10n.lifeExpectancyYears(user.lifeExpectancy)}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  '${l10n.gridLifeLived}: ${l10n.percentageValue((user.lifePercentage * 100).toStringAsFixed(1))}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                ),
                const SizedBox(height: 40),
                Text(
                  l10n.gridUnderDevelopment,
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Text('${l10n.errorLoadingData}: $error'),
        ),
      ),
    );
  }
}
