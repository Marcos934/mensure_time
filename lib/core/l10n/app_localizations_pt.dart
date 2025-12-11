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

  // Format helpers
  @override
  String ageYears(int age) => '$age anos';

  @override
  String lifeExpectancyYears(int years) => '$years anos';

  @override
  String percentageValue(String percentage) => '$percentage%';
}
