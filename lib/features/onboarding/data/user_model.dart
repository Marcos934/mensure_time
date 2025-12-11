import '../../../core/constants/app_constants.dart';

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

  /// Calcula a idade atual
  int get currentAge {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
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
