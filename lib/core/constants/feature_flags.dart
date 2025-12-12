/// Feature Flags do aplicativo
class FeatureFlags {
  /// Modo Debug - Habilita logs detalhados e persistência de dados de acesso
  static const bool debugMode = false;

  /// Habilita logs de performance
  static const bool enablePerformanceLogs = debugMode;

  /// Habilita persistência de dados de acesso no SQLite
  static const bool enableAccessLogging = debugMode;

  /// Mostra informações de debug na UI
  static const bool showDebugInfo = debugMode;

  /// Intervalo de atualização do tempo (em segundos)
  /// Em modo debug, pode ser mais rápido para testes
  static const int timeUpdateIntervalSeconds = debugMode ? 1 : 1;

  /// Duração da animação de preenchimento (em milissegundos)
  static const int fillAnimationDuration = debugMode ? 600 : 800;
}
