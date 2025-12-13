import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Painter para desenhar uma célula líquida com animação de onda
class LiquidCellPainter extends CustomPainter {
  final double fillPercentage; // 0.0 a 1.0
  final double wavePhase; // Fase da onda para animação (0.0 a 2π)
  final bool isPast;
  final bool isPresent;
  final bool isFuture;
  final Color liquidColor; // Cor atual (já com animação aplicada)
  final double breathingValue; // Valor do breathing effect (0.8 a 1.0)

  LiquidCellPainter({
    required this.fillPercentage,
    required this.wavePhase,
    required this.isPast,
    required this.isPresent,
    required this.isFuture,
    required this.liquidColor,
    required this.breathingValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Desenhar líquido (se tiver preenchimento)
    if (fillPercentage > 0) {
      _drawLiquid(canvas, rect);
    }

    // Desenhar borda por cima
    _drawBorder(canvas, rect);
  }

  void _drawBorder(Canvas canvas, Rect rect) {
    final borderPaint = Paint()
      ..color = AppTheme.gridBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      borderPaint,
    );
  }

  void _drawLiquid(Canvas canvas, Rect rect) {
    // Usar cor já calculada (com animação aplicada)
    final liquidPaint = Paint()
      ..color = liquidColor
      ..style = PaintingStyle.fill;

    // Clipar para não ultrapassar os limites arredondados
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
    );

    // Se for passado (100%), preencher completamente SEM onda
    if (isPast || fillPercentage >= 0.99) {
      canvas.drawRect(rect, liquidPaint);
      canvas.restore();
      return;
    }

    // Se for futuro, não desenhar nada
    if (isFuture) {
      canvas.restore();
      return;
    }

    // Para presente, desenhar com onda
    final liquidWidth = rect.width * fillPercentage;
    final path = Path();

    // Começar do canto inferior esquerdo
    path.moveTo(rect.left, rect.bottom);

    // Subir pela esquerda
    path.lineTo(rect.left, rect.top);

    // Ir até o topo da borda direita do líquido
    path.lineTo(rect.left + liquidWidth, rect.top);

    // Desenhar a onda descendo
    _drawWaveSurface(path, rect.left + liquidWidth, rect);

    // Fechar o path voltando pela base
    path.lineTo(rect.left, rect.bottom);
    path.close();

    canvas.drawPath(path, liquidPaint);
    canvas.restore();
  }

  void _drawWaveSurface(Path path, double x, Rect rect) {
    const amplitude = 2.5; // Amplitude menor para onda mais suave
    const frequency = 0.08; // Frequência ajustada

    // Desenhar onda vertical (na borda direita do líquido)
    const steps = 40;
    final stepHeight = rect.height / steps;

    for (int i = 0; i <= steps; i++) {
      final y = rect.top + (i * stepHeight);

      // Função senoidal: x_offset = Amplitude * sin(Frequencia * y + Fase)
      final xOffset = amplitude * math.sin(frequency * y + wavePhase);

      path.lineTo(x + xOffset, y);
    }
  }

  @override
  bool shouldRepaint(LiquidCellPainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.isPast != isPast ||
        oldDelegate.isPresent != isPresent ||
        oldDelegate.isFuture != isFuture ||
        oldDelegate.liquidColor != liquidColor ||
        oldDelegate.breathingValue != breathingValue;
  }
}
