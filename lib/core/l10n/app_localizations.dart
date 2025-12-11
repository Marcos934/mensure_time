import 'package:flutter/material.dart';
import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

/// Classe base para localização do app
abstract class AppLocalizations {
  // Onboarding
  String get appTitle;
  String get appSubtitle;
  String get onboardingWelcome;
  String get onboardingDescription;

  // Form Fields
  String get nameLabel;
  String get nameHint;
  String get birthDateLabel;
  String get birthDateHint;
  String get genderLabel;
  String get countryLabel;

  // Gender
  String get genderMale;
  String get genderFemale;

  // Country
  String get countryBrazil;

  // Buttons
  String get buttonStart;
  String get buttonContinue;
  String get buttonCancel;
  String get buttonSave;

  // Validation Messages
  String get validationNameRequired;
  String get validationNameTooShort;
  String get validationBirthDateRequired;

  // Error Messages
  String get errorSavingData;
  String get errorLoadingData;

  // Grid Page
  String get gridTitle;
  String get gridSettings;
  String get gridHello;
  String get gridAge;
  String get gridLifeExpectancy;
  String get gridLifeLived;
  String get gridUnderDevelopment;

  // Time Units
  String get timeSeconds;
  String get timeMinutes;
  String get timeHours;
  String get timeDays;
  String get timeMonths;
  String get timeYears;

  // Format helpers
  String ageYears(int age);
  String lifeExpectancyYears(int years);
  String percentageValue(String percentage);

  /// Obtém a instância de localização baseada no locale
  static AppLocalizations of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return _getLocalization(locale);
  }

  static AppLocalizations _getLocalization(Locale locale) {
    switch (locale.languageCode) {
      case 'pt':
        return AppLocalizationsPt();
      case 'en':
        return AppLocalizationsEn();
      default:
        return AppLocalizationsPt(); // Padrão PT-BR
    }
  }

  /// Lista de locales suportados
  static const List<Locale> supportedLocales = [
    Locale('pt', 'BR'), // Português Brasil
    Locale('en', 'US'), // Inglês
  ];

  /// Delegate de localização
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();
}

/// Delegate para carregar as localizações
class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['pt', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations._getLocalization(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
