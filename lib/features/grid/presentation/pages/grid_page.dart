import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/feature_flags.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/settings/color_settings_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../onboarding/data/user_providers.dart';
import '../../data/grid_providers.dart';
import '../widgets/liquid_grid_widget.dart';
import '../widgets/zoom_controls_widget.dart';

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
        centerTitle: true,
        actions: [
          // Botão de configurações de cores (apenas em Debug Mode)
          if (FeatureFlags.debugMode)
            IconButton(
              icon: const Icon(Icons.palette_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ColorSettingsPage(),
                  ),
                );
              },
              tooltip: '🎨 Configuração de Cores (Debug)',
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // TODO: Implementar tela de configurações gerais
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

          // Observar o percentual de vida em tempo real
          final realTimePercentage = ref.watch(realTimeLifePercentageProvider);

          // Observar o zoom level para ajustar casas decimais
          final zoomLevel = ref.watch(zoomLevelProvider);

          return Column(
            children: [
              // Header com informações do usuário
              _buildUserHeader(context, l10n, user, realTimePercentage, zoomLevel),

              const SizedBox(height: 16),

              // Controles de zoom
              const ZoomControlsWidget(),

              const SizedBox(height: 16),

              // Grid líquido
              const Expanded(
                child: LiquidGridWidget(),
              ),
            ],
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

  Widget _buildUserHeader(
    BuildContext context,
    AppLocalizations l10n,
    user,
    double realTimePercentage,
    zoomLevel,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.backgroundColor,
            AppTheme.gridEmptyColor.withOpacity(0.3),
          ],
        ),
      ),
      child: Column(
        children: [
          Text(
            '${l10n.gridHello}, ${user.name}!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatChip(
                context,
                l10n.gridAge,
                l10n.ageYears(user.currentAge),
              ),
              const SizedBox(width: 12),
              _buildStatChip(
                context,
                l10n.gridLifeLived,
                l10n.percentageValue(
                    (realTimePercentage * 100).toStringAsFixed(
                      zoomLevel.timeUnit.lifePercentageDecimalPlaces,
                    )),
                isHighlight: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isHighlight
            ? AppTheme.primaryColor.withOpacity(0.2)
            : AppTheme.gridEmptyColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighlight ? AppTheme.primaryColor : AppTheme.gridBorderColor,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isHighlight
                  ? AppTheme.primaryColor
                  : AppTheme.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

