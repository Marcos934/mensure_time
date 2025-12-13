import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../onboarding/data/user_providers.dart';
import 'zoom_level_model.dart';

/// Provider do nível de zoom atual
final currentZoomLevelProvider = StateProvider<int>((ref) {
  return ZoomLevel.defaultLevel.level; // Nível 2 (Horas) como padrão
});

/// Notifier para controlar o timer adaptativo sem piscar
class CurrentTimeNotifier extends StateNotifier<DateTime> {
  Timer? _timer;
  Duration _currentInterval = const Duration(milliseconds: 50);

  CurrentTimeNotifier() : super(DateTime.now()) {
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_currentInterval, (_) {
      state = DateTime.now();
    });
  }

  /// Atualiza o intervalo do timer sem perder o estado
  void updateInterval(Duration newInterval) {
    if (newInterval != _currentInterval) {
      _currentInterval = newInterval;
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider do tempo atual com timer adaptativo
final currentTimeNotifierProvider = StateNotifierProvider<CurrentTimeNotifier, DateTime>((ref) {
  final notifier = CurrentTimeNotifier();

  // Observar mudanças no zoom level e atualizar o intervalo
  ref.listen<ZoomLevel>(
    zoomLevelProvider,
    (previous, next) {
      notifier.updateInterval(next.timeUnit.timerUpdateInterval);
    },
  );

  return notifier;
});

/// Provider compatível com o código existente (wrapper)
final currentTimeProvider = Provider<AsyncValue<DateTime>>((ref) {
  final currentTime = ref.watch(currentTimeNotifierProvider);
  return AsyncValue.data(currentTime);
});

/// Provider para obter o ZoomLevel atual
final zoomLevelProvider = Provider<ZoomLevel>((ref) {
  final level = ref.watch(currentZoomLevelProvider);
  return ZoomLevel.getLevel(level);
});

/// Provider para calcular o percentual de vida vivida em tempo real
final realTimeLifePercentageProvider = Provider<double>((ref) {
  final timeAsync = ref.watch(currentTimeProvider);
  final userAsync = ref.watch(userNotifierProvider);

  return timeAsync.when(
    data: (currentTime) {
      return userAsync.when(
        data: (user) {
          if (user == null) return 0.0;

          // Calcular total de segundos de vida esperada
          final totalLifeSeconds = user.lifeExpectancy * 365.25 * 24 * 60 * 60;

          // Calcular segundos vividos até agora
          final livedSeconds = currentTime.difference(user.birthDate).inSeconds.toDouble();

          // Adicionar fração de milissegundos para precisão extra
          final millisecondFraction = currentTime.millisecond / 1000.0;
          final preciseLifedSeconds = livedSeconds + millisecondFraction;

          // Retornar percentual (0.0 a 1.0)
          return (preciseLifedSeconds / totalLifeSeconds).clamp(0.0, 1.0);
        },
        loading: () => 0.0,
        error: (_, __) => 0.0,
      );
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

/// Provider para calcular dados do grid
final gridDataProvider = Provider<GridData>((ref) {
  final zoomLevel = ref.watch(zoomLevelProvider);
  final timeAsync = ref.watch(currentTimeProvider);
  final userAsync = ref.watch(userNotifierProvider);

  return timeAsync.when(
    data: (currentTime) {
      return userAsync.when(
        data: (user) {
          if (user == null) {
            return GridData.empty();
          }

          final totalCells = zoomLevel.timeUnit.getCellCount(user.birthDate);
          double completedCells;

          // Para segundos, calcula direto com o currentTime (sem provider separado)
          if (zoomLevel.timeUnit == TimeUnit.seconds) {
            // Usa o MESMO DateTime para segundo e milissegundo
            // Evita bug de sincronização
            final second = currentTime.second.toDouble();
            final millisecond = currentTime.millisecond.toDouble();
            completedCells = second + (millisecond / 1000.0);
          } else {
            // Para outros níveis, usa o cálculo normal
            completedCells = zoomLevel.timeUnit.getCompletedCells(
              user.birthDate,
              user.lifeExpectancy,
            );
          }

          return GridData(
            totalCells: totalCells,
            completedCells: completedCells,
            currentTime: currentTime,
            zoomLevel: zoomLevel,
          );
        },
        loading: () => GridData.empty(),
        error: (_, __) => GridData.empty(),
      );
    },
    loading: () => GridData.empty(),
    error: (_, __) => GridData.empty(),
  );
});

/// Dados do grid
class GridData {
  final int totalCells;
  final double completedCells;
  final DateTime currentTime;
  final ZoomLevel zoomLevel;

  GridData({
    required this.totalCells,
    required this.completedCells,
    required this.currentTime,
    required this.zoomLevel,
  });

  factory GridData.empty() {
    return GridData(
      totalCells: 0,
      completedCells: 0,
      currentTime: DateTime.now(),
      zoomLevel: ZoomLevel.defaultLevel,
    );
  }

  /// Verifica se uma célula está no passado, presente ou futuro
  CellState getCellState(int cellIndex) {
    if (cellIndex < completedCells.floor()) {
      return CellState.past;
    } else if (cellIndex == completedCells.floor()) {
      return CellState.present;
    } else {
      return CellState.future;
    }
  }

  /// Retorna o percentual de preenchimento de uma célula
  double getCellFillPercentage(int cellIndex) {
    final fraction = completedCells - completedCells.floor();

    if (cellIndex < completedCells.floor()) {
      return 1.0; // Completamente preenchida
    } else if (cellIndex == completedCells.floor()) {
      // Preenchimento parcial da célula atual
      // A fração representa o quanto da célula ATUAL está preenchida
      return fraction;
    } else {
      return 0.0; // Vazia
    }
  }
}

/// Estado de uma célula
enum CellState {
  past,    // 100% preenchido
  present, // Preenchimento parcial com animação
  future,  // 0% preenchido
}
