import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/zoom_level_model.dart';

/// Widget de tooltip que mostra informações detalhadas sobre uma célula
class CellTooltipWidget extends StatelessWidget {
  final DateTime cellDateTime;
  final TimeUnit timeUnit;
  final Offset position;
  final VoidCallback onDismiss;

  const CellTooltipWidget({
    super.key,
    required this.cellDateTime,
    required this.timeUnit,
    required this.position,
    required this.onDismiss,
  });

  String _formatDateTime() {
    switch (timeUnit) {
      case TimeUnit.seconds:
        return DateFormat('dd/MM/yyyy HH:mm:ss').format(cellDateTime);
      case TimeUnit.minutes:
        return DateFormat('dd/MM/yyyy HH:mm').format(cellDateTime);
      case TimeUnit.hours:
        return DateFormat('dd/MM/yyyy HH:00').format(cellDateTime);
      case TimeUnit.days:
        return DateFormat('dd/MM/yyyy').format(cellDateTime);
      case TimeUnit.months:
        return DateFormat('MMMM yyyy', 'pt_BR').format(cellDateTime);
      case TimeUnit.years:
        return cellDateTime.year.toString();
    }
  }

  String _getUnitLabel() {
    switch (timeUnit) {
      case TimeUnit.seconds:
        return 'Segundo';
      case TimeUnit.minutes:
        return 'Minuto';
      case TimeUnit.hours:
        return 'Hora';
      case TimeUnit.days:
        return 'Dia';
      case TimeUnit.months:
        return 'Mês';
      case TimeUnit.years:
        return 'Ano';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned(
              left: position.dx - 100,
              top: position.dy - 80,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                color: AppTheme.gridEmptyColor,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 200,
                    maxWidth: 280,
                  ),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_outlined,
                            color: AppTheme.primaryColor,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getUnitLabel(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDateTime(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Toque para fechar',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.textSecondaryColor.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
