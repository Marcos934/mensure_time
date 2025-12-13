import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../constants/feature_flags.dart';
import '../database/database_helper.dart';

/// Gerenciador de sessões do app
class SessionManager {
  static final SessionManager instance = SessionManager._init();
  SessionManager._init();

  String? _currentSessionId;
  final _uuid = const Uuid();

  /// Obtém ou cria a sessão atual
  String get currentSessionId {
    _currentSessionId ??= _uuid.v4();
    return _currentSessionId!;
  }

  /// Inicia uma nova sessão
  Future<void> startSession() async {
    final sessionId = currentSessionId;
    await DatabaseHelper.instance.startSession(sessionId);

    if (FeatureFlags.debugMode) {
      debugPrint('[DEBUG] New session started: $sessionId');
    }
  }

  /// Finaliza a sessão atual
  Future<void> endSession() async {
    if (_currentSessionId != null) {
      await DatabaseHelper.instance.endSession(_currentSessionId!);

      if (FeatureFlags.debugMode) {
        debugPrint('[DEBUG] Session ended: $_currentSessionId');
      }

      _currentSessionId = null;
    }
  }

  /// Registra acesso ao grid
  Future<void> logGridAccess({
    required int zoomLevel,
    required String timeUnit,
    required double fillPercentage,
  }) async {
    if (!FeatureFlags.enableAccessLogging) return;

    await DatabaseHelper.instance.logAccess(
      zoomLevel: zoomLevel,
      timeUnit: timeUnit,
      fillPercentage: fillPercentage,
      sessionId: currentSessionId,
    );
  }
}
