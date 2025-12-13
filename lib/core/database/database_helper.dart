import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/feature_flags.dart';

/// Helper para gerenciar o banco de dados Hive
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  static const String _accessLogsBox = 'access_logs';
  static const String _sessionsBox = 'sessions';
  static const String _configBox = 'config';

  bool _initialized = false;

  /// Inicializa o Hive
  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    // Abrir boxes
    await Hive.openBox(_accessLogsBox);
    await Hive.openBox(_sessionsBox);
    await Hive.openBox(_configBox);

    _initialized = true;

    if (FeatureFlags.debugMode) {
      debugPrint('[DEBUG] Hive initialized successfully');
    }
  }

  /// Registra um acesso ao grid
  Future<void> logAccess({
    required int zoomLevel,
    required String timeUnit,
    required double fillPercentage,
    required String sessionId,
  }) async {
    if (!FeatureFlags.enableAccessLogging) return;

    await init();

    final box = Hive.box(_accessLogsBox);
    final data = {
      'timestamp': DateTime.now().toIso8601String(),
      'zoom_level': zoomLevel,
      'time_unit': timeUnit,
      'fill_percentage': fillPercentage,
      'session_id': sessionId,
    };

    await box.add(data);

    if (FeatureFlags.debugMode) {
      debugPrint('[DEBUG] Access logged: $data');
    }
  }

  /// Inicia uma nova sessão
  Future<void> startSession(String sessionId) async {
    if (!FeatureFlags.enableAccessLogging) return;

    await init();

    final box = Hive.box(_sessionsBox);
    await box.put(sessionId, {
      'id': sessionId,
      'start_time': DateTime.now().toIso8601String(),
    });

    if (FeatureFlags.debugMode) {
      debugPrint('[DEBUG] Session started: $sessionId');
    }
  }

  /// Finaliza uma sessão
  Future<void> endSession(String sessionId) async {
    if (!FeatureFlags.enableAccessLogging) return;

    await init();

    final box = Hive.box(_sessionsBox);
    final session = box.get(sessionId);

    if (session != null) {
      final startTime = DateTime.parse(session['start_time'] as String);
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inSeconds;

      await box.put(sessionId, {
        ...session as Map,
        'end_time': endTime.toIso8601String(),
        'duration_seconds': duration,
      });

      if (FeatureFlags.debugMode) {
        debugPrint('[DEBUG] Session ended: $sessionId (${duration}s)');
      }
    }
  }

  /// Obtém estatísticas de uso
  Future<Map<String, dynamic>> getUsageStats() async {
    await init();

    final accessBox = Hive.box(_accessLogsBox);
    final sessionsBox = Hive.box(_sessionsBox);

    final totalAccesses = accessBox.length;
    final totalSessions = sessionsBox.length;

    // Calcular duração média das sessões
    double avgDuration = 0.0;
    int completedSessions = 0;

    for (var session in sessionsBox.values) {
      final sessionMap = session as Map;
      if (sessionMap.containsKey('duration_seconds')) {
        avgDuration += (sessionMap['duration_seconds'] as int).toDouble();
        completedSessions++;
      }
    }

    if (completedSessions > 0) {
      avgDuration /= completedSessions;
    }

    return {
      'total_accesses': totalAccesses,
      'total_sessions': totalSessions,
      'avg_session_duration': avgDuration,
    };
  }

  /// Limpa logs antigos (mais de 30 dias)
  Future<void> cleanOldLogs() async {
    if (!FeatureFlags.enableAccessLogging) return;

    await init();

    final box = Hive.box(_accessLogsBox);
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));

    final keysToDelete = <dynamic>[];

    for (var i = 0; i < box.length; i++) {
      final log = box.getAt(i) as Map;
      final timestamp = DateTime.parse(log['timestamp'] as String);

      if (timestamp.isBefore(thirtyDaysAgo)) {
        keysToDelete.add(box.keyAt(i));
      }
    }

    for (var key in keysToDelete) {
      await box.delete(key);
    }

    if (FeatureFlags.debugMode) {
      debugPrint('[DEBUG] Cleaned ${keysToDelete.length} old logs');
    }
  }

  /// Salva uma configuração
  Future<void> setConfig(String key, dynamic value) async {
    await init();
    final box = Hive.box(_configBox);
    await box.put(key, value);

    if (FeatureFlags.debugMode) {
      debugPrint('[DEBUG] Config saved: $key = $value');
    }
  }

  /// Obtém uma configuração
  Future<T?> getConfig<T>(String key) async {
    await init();
    final box = Hive.box(_configBox);
    return box.get(key) as T?;
  }

  /// Fecha todos os boxes
  Future<void> close() async {
    await Hive.close();
  }
}
