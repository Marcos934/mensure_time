import '../../../core/constants/app_constants.dart';
import '../../grid/data/zoom_level_model.dart';

/// Modelo de dados do usuário
class UserModel {
  final String name;
  final DateTime birthDate;
  final Gender gender;
  final Country country;

  UserModel({
    required this.name,
    required this.birthDate,
    required this.gender,
    required this.country,
  });

  /// Calcula a expectativa de vida baseada no gênero
  int get lifeExpectancy => gender.lifeExpectancy;

  /// Calcula a idade atual em anos inteiros
  int get currentAge {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// Calcula a idade precisa com base no nível de zoom (TimeUnit)
  String getPreciseAge({required TimeUnit timeUnit}) {
    final components = _calculateAgeComponents(birthDate);
    final years = components['years'];
    final months = components['months'];
    final days = components['days'];
    final hours = components['hours'];
    final minutes = components['minutes'];
    final seconds = components['seconds'];

    switch (timeUnit) {
      case TimeUnit.years:
        return '$years anos';
      case TimeUnit.months:
        return '$years a, $months m';
      case TimeUnit.days:
      case TimeUnit.hours:
      case TimeUnit.minutes:
      case TimeUnit.seconds:
        return '$years a, $months m, $days d';
    }
  }

  /// Helper para calcular os componentes da idade (anos, meses, dias, etc.)
  Map<String, int> _calculateAgeComponents(DateTime birth) {
    DateTime now = DateTime.now();

    int years = now.year - birth.year;
    int months = now.month - birth.month;
    int days = now.day - birth.day;
    int hours = now.hour - birth.hour;
    int minutes = now.minute - birth.minute;
    int seconds = now.second - birth.second;

    if (seconds < 0) {
      seconds += 60;
      minutes--;
    }
    if (minutes < 0) {
      minutes += 60;
      hours--;
    }
    if (hours < 0) {
      hours += 24;
      days--;
    }
    if (days < 0) {
      months--;
      // Adiciona os dias do mês anterior ao atual
      days += DateTime(now.year, now.month, 0).day;
    }
    if (months < 0) {
      months += 12;
      years--;
    }

    return {
      'years': years,
      'months': months,
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': seconds,
    };
  }

  /// Calcula quantos anos de vida já foram vividos em porcentagem
  double get lifePercentage {
    return (currentAge / lifeExpectancy).clamp(0.0, 1.0);
  }

  /// Converte para Map para salvar no SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'birthDate': birthDate.toIso8601String(),
      'gender': gender.name,
      'country': country.name,
    };
  }

  /// Cria a partir de Map do SharedPreferences
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      gender: Gender.values.firstWhere((e) => e.name == json['gender']),
      country: Country.values.firstWhere((e) => e.name == json['country']),
    );
  }

  /// Cria uma cópia com campos modificados
  UserModel copyWith({
    String? name,
    DateTime? birthDate,
    Gender? gender,
    Country? country,
  }) {
    return UserModel(
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      country: country ?? this.country,
    );
  }
}
