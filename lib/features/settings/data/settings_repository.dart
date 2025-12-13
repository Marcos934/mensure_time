import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_model.dart';

/// Repositório para gerenciar configurações do aplicativo
class SettingsRepository {
  static const String _settingsKey = 'app_settings';

  /// Carrega as configurações salvas
  Future<SettingsModel> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);

      if (settingsJson == null) {
        return SettingsModel.defaultSettings;
      }

      final Map<String, dynamic> json = jsonDecode(settingsJson);
      return SettingsModel.fromJson(json);
    } catch (e) {
      return SettingsModel.defaultSettings;
    }
  }

  /// Salva as configurações
  Future<bool> saveSettings(SettingsModel settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(settings.toJson());
      return await prefs.setString(_settingsKey, settingsJson);
    } catch (e) {
      return false;
    }
  }

  /// Reseta as configurações para valores padrão
  Future<bool> resetSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_settingsKey);
    } catch (e) {
      return false;
    }
  }
}
