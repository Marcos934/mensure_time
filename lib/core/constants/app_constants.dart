/// Constantes do Sistema - Mensure o Tempo
class AppConstants {
  // Informações do App
  static const String appName = "MENSURE_O_TEMPO";
  static const String appVersion = "1.0.0";

  // Expectativas de Vida (Brasil - IBGE)
  static const int lifeExpectancyBrMale = 73;
  static const int lifeExpectancyBrFemale = 80;
  static const int lifeExpectancyBrAverage = 76;

  // Níveis de Zoom
  static const int zoomLevelSeconds = 0;
  static const int zoomLevelMinutes = 1;
  static const int zoomLevelHours = 2;
  static const int zoomLevelDays = 3;
  static const int zoomLevelMonths = 4;
  static const int zoomLevelYears = 5;

  // Zoom padrão (Horas - O Dia Atual)
  static const int defaultZoomLevel = zoomLevelHours;

  // Configurações de Performance
  static const int targetFPS = 60;

  // Configurações da Onda
  static const double waveAmplitude = 3.0;
  static const double waveFrequency = 0.05;
  static const double waveSpeed = 0.05;

  // Keys para SharedPreferences
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyUserName = 'user_name';
  static const String keyUserBirthDate = 'user_birth_date';
  static const String keyUserGender = 'user_gender';
  static const String keyUserCountry = 'user_country';
}

/// Enum para Gênero
enum Gender {
  male,
  female;

  String get displayName {
    switch (this) {
      case Gender.male:
        return 'Masculino';
      case Gender.female:
        return 'Feminino';
    }
  }

  int get lifeExpectancy {
    switch (this) {
      case Gender.male:
        return AppConstants.lifeExpectancyBrMale;
      case Gender.female:
        return AppConstants.lifeExpectancyBrFemale;
    }
  }
}

/// Enum para País/Naturalidade
enum Country {
  brazil;

  String get displayName {
    switch (this) {
      case Country.brazil:
        return 'Brasil';
    }
  }
}
