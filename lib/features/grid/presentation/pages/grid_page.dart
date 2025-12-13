import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/feature_flags.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/settings/color_settings_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../onboarding/data/user_providers.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../data/grid_providers.dart';
import '../widgets/current_time_widget.dart';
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
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              );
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
              _buildModernUserHeader(context, l10n, user, realTimePercentage, zoomLevel),

              const SizedBox(height: 16),

              // Controles de zoom
              const ZoomControlsWidget(),

              const SizedBox(height: 16),

              // Grid líquido com animação de transição
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: LiquidGridWidget(
                    key: ValueKey<int>(zoomLevel.level),
                  ),
                ),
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

  Widget _buildModernUserHeader(
    BuildContext context,
    AppLocalizations l10n,
    user,
    double realTimePercentage,
    zoomLevel,
  ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${l10n.gridHello}, ${user.name}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimaryColor,
                    ),
              ),
              subtitle: const CurrentTimeWidget(),
              trailing: const CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildModernStatCard(
                    context,
                    icon: Icons.cake_outlined,
                    label: l10n.gridAge,
                    value: user.getPreciseAge(timeUnit: zoomLevel.timeUnit),
                    color: AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernStatCard(
                    context,
                    icon: Icons.hourglass_bottom_outlined,
                    label: l10n.gridLifeLived,
                    value: l10n.percentageValue(
                        (realTimePercentage * 100).toStringAsFixed(
                      zoomLevel.timeUnit.lifePercentageDecimalPlaces,
                    )),
                    color: AppTheme.primaryColor,
                    isHighlight: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondaryColor,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
