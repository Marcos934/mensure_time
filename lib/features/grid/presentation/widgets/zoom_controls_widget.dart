import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/grid_providers.dart';
import '../../data/zoom_level_model.dart';

/// Widget de controles de zoom
class ZoomControlsWidget extends ConsumerWidget {
  const ZoomControlsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLevel = ref.watch(currentZoomLevelProvider);
    final canZoomIn = currentLevel > 0;
    final canZoomOut = currentLevel < 5;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.gridEmptyColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppTheme.gridBorderColor,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Botão Zoom In (-)
          _buildZoomButton(
            context: context,
            icon: Icons.remove,
            enabled: canZoomIn,
            onTap: () {
              if (canZoomIn) {
                HapticFeedback.mediumImpact();
                ref.read(currentZoomLevelProvider.notifier).state =
                    currentLevel - 1;
              }
            },
          ),

          const SizedBox(width: 16),

          // Indicador de nível
          _buildLevelIndicator(context, currentLevel),

          const SizedBox(width: 16),

          // Botão Zoom Out (+)
          _buildZoomButton(
            context: context,
            icon: Icons.add,
            enabled: canZoomOut,
            onTap: () {
              if (canZoomOut) {
                HapticFeedback.mediumImpact();
                ref.read(currentZoomLevelProvider.notifier).state =
                    currentLevel + 1;
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton({
    required BuildContext context,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled
              ? AppTheme.primaryColor.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: enabled ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildLevelIndicator(BuildContext context, int level) {
    final zoomLevel = ZoomLevel.getLevel(level);
    final l10n = AppLocalizations.of(context);
    String unitName;

    switch (zoomLevel.timeUnit) {
      case TimeUnit.seconds:
        unitName = l10n.timeSeconds;
        break;
      case TimeUnit.minutes:
        unitName = l10n.timeMinutes;
        break;
      case TimeUnit.hours:
        unitName = l10n.timeHours;
        break;
      case TimeUnit.days:
        unitName = l10n.timeDays;
        break;
      case TimeUnit.months:
        unitName = l10n.timeMonths;
        break;
      case TimeUnit.years:
        unitName = l10n.timeYears;
        break;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          unitName,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(6, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: index == level
                    ? AppTheme.primaryColor
                    : AppTheme.gridBorderColor,
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ],
    );
  }
}
