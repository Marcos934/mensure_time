import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Modelo de configuração de cores (apenas Debug Mode)
class ColorSettings {
  final Color liquidPastColor;
  final Color liquidPresentColor;

  ColorSettings({
    required this.liquidPastColor,
    required this.liquidPresentColor,
  });

  /// Configuração padrão baseada em psicologia das cores
  factory ColorSettings.defaultSettings() {
    return ColorSettings(
      liquidPastColor: AppTheme.liquidPastColor,
      liquidPresentColor: AppTheme.liquidColor,
    );
  }

  /// Converter para Map para salvar
  Map<String, dynamic> toJson() {
    return {
      'liquidPastColor': liquidPastColor.value,
      'liquidPresentColor': liquidPresentColor.value,
    };
  }

  /// Criar a partir de Map
  factory ColorSettings.fromJson(Map<String, dynamic> json) {
    return ColorSettings(
      liquidPastColor: Color(json['liquidPastColor'] as int),
      liquidPresentColor: Color(json['liquidPresentColor'] as int),
    );
  }

  /// Copiar com novos valores
  ColorSettings copyWith({
    Color? liquidPastColor,
    Color? liquidPresentColor,
  }) {
    return ColorSettings(
      liquidPastColor: liquidPastColor ?? this.liquidPastColor,
      liquidPresentColor: liquidPresentColor ?? this.liquidPresentColor,
    );
  }
}
