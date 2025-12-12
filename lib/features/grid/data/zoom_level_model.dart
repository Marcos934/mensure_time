import '../../../core/constants/app_constants.dart';

/// Representa uma unidade de tempo
enum TimeUnit {
  seconds,
  minutes,
  hours,
  days,
  months,
  years;

  /// Retorna o número de casas decimais ideal para o percentual de vida
  /// baseado na granularidade deste nível de zoom
  int get lifePercentageDecimalPlaces {
    switch (this) {
      case TimeUnit.seconds:
        return 10; // Mudança visível a cada segundo
      case TimeUnit.minutes:
        return 9; // Mudança visível a cada minuto
      case TimeUnit.hours:
        return 7; // Mudança visível a cada hora
      case TimeUnit.days:
        return 5; // Mudança visível a cada dia
      case TimeUnit.months:
        return 3; // Mudança visível a cada mês
      case TimeUnit.years:
        return 2; // Mudança visível a cada ano
    }
  }

  /// Retorna a duração ideal do timer para este nível de zoom
  /// Otimização: reduz frequência de atualização para economizar bateria/CPU
  Duration get timerUpdateInterval {
    switch (this) {
      case TimeUnit.seconds:
        return const Duration(milliseconds: 50); // 20 FPS - animação suave
      case TimeUnit.minutes:
        return const Duration(milliseconds: 500); // 2 FPS - atualiza 2x/s
      case TimeUnit.hours:
        return const Duration(seconds: 10); // Atualiza a cada 10s
      case TimeUnit.days:
        return const Duration(minutes: 1); // Atualiza a cada minuto
      case TimeUnit.months:
        return const Duration(minutes: 5); // Atualiza a cada 5 minutos
      case TimeUnit.years:
        return const Duration(hours: 1); // Atualiza a cada hora
    }
  }

  /// Retorna o número de células para este nível
  int getCellCount(DateTime birthDate) {
    final now = DateTime.now();

    switch (this) {
      case TimeUnit.seconds:
        return 60; // Segundos no minuto atual
      case TimeUnit.minutes:
        return 60; // Minutos na hora atual
      case TimeUnit.hours:
        return 24; // Horas no dia atual
      case TimeUnit.days:
        final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
        return daysInMonth; // Dias no mês atual
      case TimeUnit.months:
        return 12; // Meses no ano atual
      case TimeUnit.years:
        // Anos na vida inteira (baseado na expectativa)
        // Aqui precisamos saber o gênero do usuário
        // Por padrão, retornamos a média
        return AppConstants.lifeExpectancyBrAverage;
    }
  }

  /// Retorna quantas células já foram preenchidas
  double getCompletedCells(DateTime birthDate, int lifeExpectancy) {
    final now = DateTime.now();

    switch (this) {
      case TimeUnit.seconds:
        // Incluir milissegundos para animação suave
        return now.second.toDouble() + (now.millisecond / 1000.0);
      case TimeUnit.minutes:
        return now.minute.toDouble() + (now.second / 60.0);
      case TimeUnit.hours:
        return now.hour.toDouble() + (now.minute / 60.0);
      case TimeUnit.days:
        return now.day.toDouble() + (now.hour / 24.0);
      case TimeUnit.months:
        final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
        final daysInYear = DateTime(now.year, 12, 31).difference(DateTime(now.year, 1, 1)).inDays + 1;
        return now.month.toDouble() + (dayOfYear % 30) / 30.0;
      case TimeUnit.years:
        final age = now.year - birthDate.year;
        final daysSinceBirthday = now.difference(DateTime(now.year, birthDate.month, birthDate.day)).inDays;
        final fraction = daysSinceBirthday / 365.0;
        return age.toDouble() + fraction.clamp(0.0, 1.0);
    }
  }
}

/// Modelo para um nível de zoom
class ZoomLevel {
  final int level;
  final TimeUnit timeUnit;
  final String contextLabel;

  const ZoomLevel({
    required this.level,
    required this.timeUnit,
    required this.contextLabel,
  });

  /// Lista de todos os níveis de zoom
  static const List<ZoomLevel> allLevels = [
    ZoomLevel(
      level: 0,
      timeUnit: TimeUnit.seconds,
      contextLabel: 'O Minuto Atual',
    ),
    ZoomLevel(
      level: 1,
      timeUnit: TimeUnit.minutes,
      contextLabel: 'A Hora Atual',
    ),
    ZoomLevel(
      level: 2,
      timeUnit: TimeUnit.hours,
      contextLabel: 'O Dia Atual',
    ),
    ZoomLevel(
      level: 3,
      timeUnit: TimeUnit.days,
      contextLabel: 'O Mês Atual',
    ),
    ZoomLevel(
      level: 4,
      timeUnit: TimeUnit.months,
      contextLabel: 'O Ano Atual',
    ),
    ZoomLevel(
      level: 5,
      timeUnit: TimeUnit.years,
      contextLabel: 'A Vida Inteira',
    ),
  ];

  /// Nível padrão (Horas - O Dia Atual)
  static const ZoomLevel defaultLevel = ZoomLevel(
    level: 2,
    timeUnit: TimeUnit.hours,
    contextLabel: 'O Dia Atual',
  );

  /// Obtém um nível pelo índice
  static ZoomLevel getLevel(int level) {
    return allLevels.firstWhere(
      (zoomLevel) => zoomLevel.level == level,
      orElse: () => defaultLevel,
    );
  }
}
