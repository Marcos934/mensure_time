import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/feature_flags.dart';
import '../../data/grid_providers.dart';
import '../../data/zoom_level_model.dart';
import 'liquid_cell_widget.dart';

/// Widget principal do Grid Líquido com suporte a Pinch-to-Zoom
class LiquidGridWidget extends ConsumerStatefulWidget {
  const LiquidGridWidget({super.key});

  @override
  ConsumerState<LiquidGridWidget> createState() => _LiquidGridWidgetState();
}

class _LiquidGridWidgetState extends ConsumerState<LiquidGridWidget> {
  double _lastScale = 1.0;
  bool _isScaling = false;
  DateTime? _lastZoomChange;

  // Debounce de 300ms entre mudanças de zoom
  static const _zoomDebounceMs = 300;

  @override
  Widget build(BuildContext context) {
    final gridData = ref.watch(gridDataProvider);

    if (gridData.totalCells == 0) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return GestureDetector(
      onScaleStart: _handleScaleStart,
      onScaleUpdate: _handleScaleUpdate,
      onScaleEnd: _handleScaleEnd,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calcular tamanho das células baseado na largura disponível
          final cellSize = _calculateCellSize(
            constraints.maxWidth,
            gridData.totalCells,
          );

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Debug Info (apenas em modo debug e nível segundos)
                  if (FeatureFlags.showDebugInfo &&
                      gridData.zoomLevel.timeUnit == TimeUnit.seconds)
                    _buildDebugInfo(context, gridData),

                  // Título do contexto
                  _buildContextLabel(context, gridData),
                  const SizedBox(height: 16),

                  // Grid de células
                  _buildGrid(gridData, cellSize),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleScaleStart(ScaleStartDetails details) {
    setState(() {
      _lastScale = 1.0;
      _isScaling = true;
    });
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (!_isScaling) return;

    final currentZoomLevel = ref.read(currentZoomLevelProvider);
    final scale = details.scale;

    // Verifica se passou o debounce time
    final now = DateTime.now();
    if (_lastZoomChange != null) {
      final diff = now.difference(_lastZoomChange!).inMilliseconds;
      if (diff < _zoomDebounceMs) {
        return;
      }
    }

    // Detectar mudança significativa de escala
    const threshold = 0.15;

    // Zoom out (afastar - diminuir zoom level)
    if (scale > _lastScale + threshold && currentZoomLevel < 5) {
      HapticFeedback.mediumImpact();
      ref.read(currentZoomLevelProvider.notifier).state = currentZoomLevel + 1;
      _lastZoomChange = now;
      setState(() {
        _lastScale = scale;
      });
    }
    // Zoom in (aproximar - aumentar zoom level)
    else if (scale < _lastScale - threshold && currentZoomLevel > 0) {
      HapticFeedback.mediumImpact();
      ref.read(currentZoomLevelProvider.notifier).state = currentZoomLevel - 1;
      _lastZoomChange = now;
      setState(() {
        _lastScale = scale;
      });
    }
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    setState(() {
      _isScaling = false;
      _lastScale = 1.0;
    });
  }

  Widget _buildDebugInfo(BuildContext context, GridData gridData) {
    final currentSecond = gridData.completedCells.floor();
    final fraction = gridData.completedCells - currentSecond;

    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.yellow, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🐛 DEBUG MODE',
            style: TextStyle(
              color: Colors.yellow,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Completed: ${gridData.completedCells.toStringAsFixed(3)}',
            style: TextStyle(color: Colors.white, fontSize: 10),
          ),
          Text(
            'Current Cell: $currentSecond (${(fraction * 100).toStringAsFixed(1)}%)',
            style: TextStyle(color: Colors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildContextLabel(BuildContext context, GridData gridData) {
    return Text(
      gridData.zoomLevel.contextLabel,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildGrid(GridData gridData, double cellSize) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(
        gridData.totalCells,
        (index) {
          final cellState = gridData.getCellState(index);
          final fillPercentage = gridData.getCellFillPercentage(index);

          return LiquidCellWidget(
            key: ValueKey('${gridData.zoomLevel.level}_$index'),
            fillPercentage: fillPercentage,
            cellState: cellState,
            cellSize: cellSize,
          );
        },
      ),
    );
  }

  double _calculateCellSize(double availableWidth, int totalCells) {
    // Calcular número de colunas baseado no total de células
    int columns;

    if (totalCells <= 24) {
      columns = 6; // Para horas (24 células)
    } else if (totalCells <= 31) {
      columns = 7; // Para dias (28-31 células)
    } else if (totalCells <= 60) {
      columns = 10; // Para segundos/minutos (60 células)
    } else {
      columns = 12; // Para anos (76+ células)
    }

    // Calcular tamanho da célula
    const spacing = 4.0;
    const padding = 32.0;
    final availableSpace = availableWidth - padding - (spacing * (columns - 1));
    final cellSize = availableSpace / columns;

    // Limitar tamanho mínimo e máximo
    return cellSize.clamp(30.0, 80.0);
  }
}
