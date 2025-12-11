import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import 'user_model.dart';

/// Repositório para gerenciar dados do usuário localmente
class UserRepository {
  /// Verifica se o onboarding foi concluído
  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;
  }

  /// Salva os dados do usuário
  Future<void> saveUserData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();

    // Salva os dados do usuário
    final userData = json.encode(user.toJson());
    await prefs.setString(AppConstants.keyUserName, userData);

    // Marca o onboarding como concluído
    await prefs.setBool(AppConstants.keyOnboardingCompleted, true);
  }

  /// Carrega os dados do usuário
  Future<UserModel?> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(AppConstants.keyUserName);

    if (userData == null) return null;

    try {
      final Map<String, dynamic> json = jsonDecode(userData);
      return UserModel.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Limpa todos os dados (útil para reset/debug)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
