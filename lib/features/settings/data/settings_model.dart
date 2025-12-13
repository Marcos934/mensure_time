/// Modelo de configurações do aplicativo
class SettingsModel {
  final String dateFormat;
  final String animationSpeed;
  final bool hapticFeedbackEnabled;
  final String languageCode;

  const SettingsModel({
    this.dateFormat = 'DD/MM/YYYY',
    this.animationSpeed = 'normal',
    this.hapticFeedbackEnabled = true,
    this.languageCode = 'pt',
  });

  /// Cria uma cópia com valores modificados
  SettingsModel copyWith({
    String? dateFormat,
    String? animationSpeed,
    bool? hapticFeedbackEnabled,
    String? languageCode,
  }) {
    return SettingsModel(
      dateFormat: dateFormat ?? this.dateFormat,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      hapticFeedbackEnabled: hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  /// Converte para Map para persistência
  Map<String, dynamic> toJson() {
    return {
      'dateFormat': dateFormat,
      'animationSpeed': animationSpeed,
      'hapticFeedbackEnabled': hapticFeedbackEnabled,
      'languageCode': languageCode,
    };
  }

  /// Cria a partir de Map
  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      dateFormat: json['dateFormat'] as String? ?? 'DD/MM/YYYY',
      animationSpeed: json['animationSpeed'] as String? ?? 'normal',
      hapticFeedbackEnabled: json['hapticFeedbackEnabled'] as bool? ?? true,
      languageCode: json['languageCode'] as String? ?? 'pt',
    );
  }

  /// Valores padrão
  static const SettingsModel defaultSettings = SettingsModel();
}
