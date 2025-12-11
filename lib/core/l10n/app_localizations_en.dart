import 'app_localizations.dart';

/// Traduções em Inglês
class AppLocalizationsEn extends AppLocalizations {
  // Onboarding
  @override
  String get appTitle => 'Measure Time';

  @override
  String get appSubtitle => 'Visualize the passage of your life\nin real time';

  @override
  String get onboardingWelcome => 'Welcome';

  @override
  String get onboardingDescription =>
      'Visualize the passage of your life in real time using fluid metaphors';

  // Form Fields
  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'What is your name?';

  @override
  String get birthDateLabel => 'Date of Birth';

  @override
  String get birthDateHint => 'MM/DD/YYYY';

  @override
  String get genderLabel => 'Gender';

  @override
  String get countryLabel => 'Country';

  // Gender
  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  // Country
  @override
  String get countryBrazil => 'Brazil';

  // Buttons
  @override
  String get buttonStart => 'Start';

  @override
  String get buttonContinue => 'Continue';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String get buttonSave => 'Save';

  // Validation Messages
  @override
  String get validationNameRequired => 'Please enter your name';

  @override
  String get validationNameTooShort => 'Name is too short';

  @override
  String get validationBirthDateRequired => 'Please select your date of birth';

  // Error Messages
  @override
  String get errorSavingData => 'Error saving data';

  @override
  String get errorLoadingData => 'Error loading data';

  // Grid Page
  @override
  String get gridTitle => 'Measure Time';

  @override
  String get gridSettings => 'Settings';

  @override
  String get gridHello => 'Hello';

  @override
  String get gridAge => 'Age';

  @override
  String get gridLifeExpectancy => 'Life expectancy';

  @override
  String get gridLifeLived => 'Life lived';

  @override
  String get gridUnderDevelopment => '🚧 Grid under development 🚧';

  // Time Units
  @override
  String get timeSeconds => 'Seconds';

  @override
  String get timeMinutes => 'Minutes';

  @override
  String get timeHours => 'Hours';

  @override
  String get timeDays => 'Days';

  @override
  String get timeMonths => 'Months';

  @override
  String get timeYears => 'Years';

  // Format helpers
  @override
  String ageYears(int age) => '$age years old';

  @override
  String lifeExpectancyYears(int years) => '$years years';

  @override
  String percentageValue(String percentage) => '$percentage%';
}
