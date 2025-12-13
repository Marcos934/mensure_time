import 'app_localizations.dart';

/// Traduções em Português Brasileiro
class AppLocalizationsPt extends AppLocalizations {
  // Onboarding
  @override
  String get appTitle => 'Mensure o Tempo';

  @override
  String get appSubtitle => 'Visualize a passagem da sua vida\nem tempo real';

  @override
  String get onboardingWelcome => 'Bem-vindo';

  @override
  String get onboardingDescription =>
      'Visualize a passagem da sua vida em tempo real usando a metáfora de fluidos';

  // Form Fields
  @override
  String get nameLabel => 'Nome';

  @override
  String get nameHint => 'Como você se chama?';

  @override
  String get birthDateLabel => 'Data de Nascimento';

  @override
  String get birthDateHint => 'DD/MM/AAAA';

  @override
  String get genderLabel => 'Sexo';

  @override
  String get countryLabel => 'Naturalidade';

  // Gender
  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Feminino';

  // Country
  @override
  String get countryBrazil => 'Brasil';

  // Buttons
  @override
  String get buttonStart => 'Começar';

  @override
  String get buttonContinue => 'Continuar';

  @override
  String get buttonCancel => 'Cancelar';

  @override
  String get buttonSave => 'Salvar';

  // Validation Messages
  @override
  String get validationNameRequired => 'Por favor, digite seu nome';

  @override
  String get validationNameTooShort => 'Nome muito curto';

  @override
  String get validationBirthDateRequired =>
      'Por favor, selecione sua data de nascimento';

  // Error Messages
  @override
  String get errorSavingData => 'Erro ao salvar dados';

  @override
  String get errorLoadingData => 'Erro ao carregar dados';

  // Grid Page
  @override
  String get gridTitle => 'Mensure o Tempo';

  @override
  String get gridSettings => 'Configurações';

  @override
  String get gridHello => 'Olá';

  @override
  String get gridAge => 'Idade';

  @override
  String get gridLifeExpectancy => 'Expectativa de vida';

  @override
  String get gridLifeLived => 'Vida vivida';

  @override
  String get gridUnderDevelopment => '🚧 Grid em desenvolvimento 🚧';

  // Time Units
  @override
  String get timeSeconds => 'Segundos';

  @override
  String get timeMinutes => 'Minutos';

  @override
  String get timeHours => 'Horas';

  @override
  String get timeDays => 'Dias';

  @override
  String get timeMonths => 'Meses';

  @override
  String get timeYears => 'Anos';

  // Settings Page
  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsGeneral => 'Geral';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsDateFormat => 'Formato de Data';

  @override
  String get settingsDateFormatDDMMYYYY => 'DD/MM/AAAA';

  @override
  String get settingsDateFormatMMDDYYYY => 'MM/DD/AAAA';

  @override
  String get settingsAnimationSpeed => 'Velocidade das Animações';

  @override
  String get settingsAnimationSpeedSlow => 'Lenta';

  @override
  String get settingsAnimationSpeedNormal => 'Normal';

  @override
  String get settingsAnimationSpeedFast => 'Rápida';

  @override
  String get settingsHapticFeedback => 'Feedback Tátil';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguagePortuguese => 'Português';

  @override
  String get settingsLanguageEnglish => 'Inglês';

  @override
  String get settingsEditProfile => 'Editar Perfil';

  @override
  String get settingsResetSettings => 'Restaurar Padrões';

  @override
  String get settingsResetConfirmTitle => 'Restaurar Configurações?';

  @override
  String get settingsResetConfirmMessage =>
      'Todas as configurações serão restauradas para os valores padrão.';

  @override
  String get settingsResetConfirmCancel => 'Cancelar';

  @override
  String get settingsResetConfirmReset => 'Restaurar';

  @override
  String get settingsVersion => 'Versão';

  @override
  String get settingsLicenses => 'Licenças';

  // Format helpers
  @override
  String ageYears(int age) => '$age anos';

  @override
  String lifeExpectancyYears(int years) => '$years anos';

  @override
  String percentageValue(String percentage) => '$percentage%';
}
