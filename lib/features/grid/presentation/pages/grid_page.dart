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
    return _BreathingStatCard(
      icon: icon,
      label: label,
      value: value,
      color: color,
      isHighlight: isHighlight,
      onTap: () {
        _showCardDetails(context, icon, label, value, color);
      },
    );
  }

  void _showCardDetails(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.gridEmptyColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(color: AppTheme.textPrimaryColor),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              label == 'Idade'
                  ? 'Sua idade calculada com precisão baseada na data de nascimento'
                  : 'Porcentagem de vida vivida baseada na expectativa de vida',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 14,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

/// Widget de card com efeito de pulsação
class _BreathingStatCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isHighlight;
  final VoidCallback onTap;

  const _BreathingStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.isHighlight,
    required this.onTap,
  });

  @override
  State<_BreathingStatCard> createState() => _BreathingStatCardState();
}

class _BreathingStatCardState extends State<_BreathingStatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;

  @override
  void initState() {
    super.initState();

    // Apenas animar se for highlight (card de percentual)
    if (widget.isHighlight) {
      _breathingController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500),
      );

      _breathingAnimation = Tween<double>(
        begin: 1.0,
        end: 1.05,
      ).animate(CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ));

      _breathingController.repeat(reverse: true);
    } else {
      _breathingController = AnimationController(vsync: this);
      _breathingAnimation = Tween<double>(begin: 1.0, end: 1.0).animate(_breathingController);
    }
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _breathingAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _breathingAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: widget.isHighlight
                    ? Border.all(
                        color: widget.color.withValues(alpha: 0.3),
                        width: 2,
                      )
                    : null,
              ),
              child: Column(
                children: [
                  Icon(widget.icon, color: widget.color, size: 28),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0.0,
                      end: double.tryParse(widget.value.replaceAll('%', '').replaceAll(',', '.')) ?? 0.0,
                    ),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      // Se for percentual, formatar com %
                      final displayValue = widget.value.contains('%')
                          ? '${value.toStringAsFixed(widget.value.split('.').length > 1 ? widget.value.split('.')[1].replaceAll('%', '').length : 0)}%'
                          : widget.value;

                      return Text(
                        displayValue,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: widget.color,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
