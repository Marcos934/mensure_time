import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/feature_flags.dart';
import '../../../../core/settings/color_settings_provider.dart';
import '../../data/grid_providers.dart';
import '../../data/zoom_level_model.dart';
import '../painters/liquid_cell_painter.dart';

/// Widget de uma célula líquida
class LiquidCellWidget extends ConsumerStatefulWidget {
  final double fillPercentage;
  final CellState cellState;
  final double cellSize;

  const LiquidCellWidget({
    super.key,
    required this.fillPercentage,
    required this.cellState,
    required this.cellSize,
  });

  @override
  ConsumerState<LiquidCellWidget> createState() => _LiquidCellWidgetState();
}

class _LiquidCellWidgetState extends ConsumerState<LiquidCellWidget>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  late AnimationController _fillController;
  late Animation<double> _fillAnimation;

  late AnimationController _colorController;
  late Animation<Color?> _colorAnimation;

  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;

  double _currentFillPercentage = 0.0;
  Color? _currentColor;
  CellState _previousState = CellState.future;

  /// Retorna a duração da animação de preenchimento baseada no nível de zoom
  int _getAnimationDuration() {
    final zoomLevel = ref.read(zoomLevelProvider);

    // Para segundos, SEM animação (já é animado pelo provider)
    if (zoomLevel.timeUnit == TimeUnit.seconds) {
      return 0; // Sem animação - valor direto do provider
    }
    // Para minutos, um pouco mais lento
    else if (zoomLevel.timeUnit == TimeUnit.minutes) {
      return 400;
    }
    // Para outros níveis, usa a duração padrão
    return FeatureFlags.fillAnimationDuration;
  }

  /// Retorna a duração da transição de cor baseada no nível de zoom
  int _getColorTransitionDuration() {
    final zoomLevel = ref.read(zoomLevelProvider);

    switch (zoomLevel.timeUnit) {
      case TimeUnit.seconds:
        return 333; // 333ms para segundos
      case TimeUnit.minutes:
        return 1000; // 1000ms para minutos (3x)
      case TimeUnit.hours:
        return 2000; // 2000ms para horas (6x)
      case TimeUnit.days:
        return 2500; // 2500ms para dias
      case TimeUnit.months:
        return 3000; // 3000ms para meses
      case TimeUnit.years:
        return 3333; // 3333ms para anos
    }
  }

  @override
  void initState() {
    super.initState();

    // Inicializar estado anterior
    _previousState = widget.cellState;

    // Controller para animar a onda continuamente (mais lento = mais suave)
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000), // 3 segundos para ciclo completo
    );

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * 3.14159, // 2π (ciclo completo)
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.linear,
    ));

    // Controller para animar o preenchimento suavemente
    _fillController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _getAnimationDuration()),
    );

    _fillAnimation = Tween<double>(
      begin: _currentFillPercentage,
      end: widget.fillPercentage,
    ).animate(CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeInOut,
    ))..addListener(() {
        setState(() {
          _currentFillPercentage = _fillAnimation.value;
        });
      });

    // Controller para animar a transição de cor
    _colorController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _getColorTransitionDuration()),
    );

    // Inicializar cor baseada no estado inicial
    final colorSettings = ref.read(colorSettingsProvider);
    _currentColor = widget.cellState == CellState.past
        ? colorSettings.liquidPastColor
        : colorSettings.liquidPresentColor;

    _colorAnimation = ColorTween(
      begin: _currentColor,
      end: _currentColor,
    ).animate(CurvedAnimation(
      parent: _colorController,
      curve: Curves.easeInOut,
    ))..addListener(() {
        setState(() {
          _currentColor = _colorAnimation.value;
        });
      });

    // Controller para efeito de pulsação (breathing) na célula presente
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000), // 2 segundos para um ciclo
    );

    _breathingAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _breathingController,
      curve: Curves.easeInOut,
    ));

    // Iniciar animação de preenchimento
    _fillController.forward();

    // Apenas animar onda e breathing se for presente
    if (widget.cellState == CellState.present) {
      _waveController.repeat();
      _breathingController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(LiquidCellWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final colorSettings = ref.read(colorSettingsProvider);

    // Detectar mudança de estado (presente → passado)
    if (widget.cellState != _previousState) {
      // Animar transição de cor
      final Color targetColor = widget.cellState == CellState.past
          ? colorSettings.liquidPastColor
          : colorSettings.liquidPresentColor;

      _colorController.duration = Duration(milliseconds: _getColorTransitionDuration());

      _colorAnimation = ColorTween(
        begin: _currentColor,
        end: targetColor,
      ).animate(CurvedAnimation(
        parent: _colorController,
        curve: Curves.easeInOut,
      ))..addListener(() {
          setState(() {
            _currentColor = _colorAnimation.value;
          });
        });

      _colorController
        ..reset()
        ..forward();

      _previousState = widget.cellState;
    }

    // Controlar animação de onda e breathing baseado no estado
    if (widget.cellState == CellState.present) {
      if (!_waveController.isAnimating) {
        _waveController.repeat();
      }
      if (!_breathingController.isAnimating) {
        _breathingController.repeat(reverse: true);
      }
    } else {
      if (_waveController.isAnimating) {
        _waveController.stop();
      }
      if (_breathingController.isAnimating) {
        _breathingController.stop();
        _breathingController.value = 1.0; // Reset para valor normal
      }
    }

    // Animar mudanças no fillPercentage
    if (widget.fillPercentage != oldWidget.fillPercentage) {
      final animDuration = _getAnimationDuration();

      // Se duração é 0 (nível segundos), atualiza direto sem animação
      if (animDuration == 0) {
        setState(() {
          _currentFillPercentage = widget.fillPercentage;
        });
      } else {
        // Atualizar duração do controller se necessário
        _fillController.duration = Duration(milliseconds: animDuration);

        _fillAnimation = Tween<double>(
          begin: _currentFillPercentage,
          end: widget.fillPercentage,
        ).animate(CurvedAnimation(
          parent: _fillController,
          curve: Curves.easeInOut,
        ))..addListener(() {
            setState(() {
              _currentFillPercentage = _fillAnimation.value;
            });
          });

        _fillController
          ..reset()
          ..forward();
      }
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    _colorController.dispose();
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorSettings = ref.watch(colorSettingsProvider);

    // Determinar cor correta baseada no estado
    final Color effectiveColor;
    if (_currentColor != null) {
      // Usar cor animada se disponível (durante transição)
      effectiveColor = _currentColor!;
    } else if (widget.cellState == CellState.past) {
      // Células do passado: cor roxa
      effectiveColor = colorSettings.liquidPastColor;
    } else if (widget.cellState == CellState.present) {
      // Célula atual: cor ciano
      effectiveColor = colorSettings.liquidPresentColor;
    } else {
      // Células futuras: cor não importa (não serão desenhadas)
      effectiveColor = colorSettings.liquidPresentColor;
    }

    return SizedBox(
      width: widget.cellSize,
      height: widget.cellSize,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _waveAnimation,
          _fillAnimation,
          _colorAnimation,
          _breathingAnimation,
        ]),
        builder: (context, child) {
          return Opacity(
            opacity: widget.cellState == CellState.present
                ? _breathingAnimation.value
                : 1.0,
            child: Container(
              decoration: widget.cellState == CellState.present
                  ? BoxDecoration(
                      border: Border.all(
                        color: effectiveColor,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    )
                  : null,
              child: CustomPaint(
                painter: LiquidCellPainter(
                  fillPercentage: _currentFillPercentage,
                  wavePhase: _waveAnimation.value,
                  isPast: widget.cellState == CellState.past,
                  isPresent: widget.cellState == CellState.present,
                  isFuture: widget.cellState == CellState.future,
                  liquidColor: effectiveColor,
                  breathingValue: _breathingAnimation.value,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
