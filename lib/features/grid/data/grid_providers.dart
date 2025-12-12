import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'zoom_level_model.dart';
import '../../onboarding/data/user_providers.dart';

/// Provider do nível de zoom atual
final currentZoomLevelProvider = StateProvider<int>((ref) {
  return ZoomLevel.defaultLevel.level; // Nível 2 (Horas) como padrão
});

/// Provider do tempo atual (atualiza a cada 50ms para animação suave)
final currentTimeProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(
    const Duration(milliseconds: 50), // 20 FPS - sincronizado com animação
    (_) => DateTime.now(),
  );
});

/// Provider para obter o ZoomLevel atual
final zoomLevelProvider = Provider<ZoomLevel>((ref) {
  final level = ref.watch(currentZoomLevelProvider);
  return ZoomLevel.getLevel(level);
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
