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

  // Settings Page
  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsDateFormat => 'Date Format';

  @override
  String get settingsDateFormatDDMMYYYY => 'DD/MM/YYYY';

  @override
  String get settingsDateFormatMMDDYYYY => 'MM/DD/YYYY';

  @override
  String get settingsAnimationSpeed => 'Animation Speed';

  @override
  String get settingsAnimationSpeedSlow => 'Slow';

  @override
  String get settingsAnimationSpeedNormal => 'Normal';

  @override
  String get settingsAnimationSpeedFast => 'Fast';

  @override
  String get settingsHapticFeedback => 'Haptic Feedback';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguagePortuguese => 'Portuguese';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsEditProfile => 'Edit Profile';

  @override
  String get settingsResetSettings => 'Reset to Defaults';

  @override
  String get settingsResetConfirmTitle => 'Reset Settings?';

  @override
  String get settingsResetConfirmMessage =>
      'All settings will be reset to default values.';

  @override
  String get settingsResetConfirmCancel => 'Cancel';

  @override
  String get settingsResetConfirmReset => 'Reset';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Licenses';

  // Format helpers
  @override
  String ageYears(int age) => '$age years old';

  @override
  String lifeExpectancyYears(int years) => '$years years';

  @override
  String percentageValue(String percentage) => '$percentage%';
}
