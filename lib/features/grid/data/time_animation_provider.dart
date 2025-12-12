import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider simples que retorna o progresso dentro do segundo atual
/// Atualiza a cada 50ms para animação suave
final timeAnimationProvider = StreamProvider<double>((ref) {
  return Stream.periodic(
    const Duration(milliseconds: 50), // 20 FPS - suave e eficiente
    (_) {
      final now = DateTime.now();
      // Retorna o progresso de 0.0 a 1.0 dentro do segundo atual
      return now.millisecond / 1000.0;
    },
  );
});
