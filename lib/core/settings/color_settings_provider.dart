import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'color_settings_model.dart';

/// Provider para gerenciar configurações de cores (Debug Mode)
final colorSettingsProvider =
    StateNotifierProvider<ColorSettingsNotifier, ColorSettings>((ref) {
  return ColorSettingsNotifier();
});

class ColorSettingsNotifier extends StateNotifier<ColorSettings> {
  static const String _storageKey = 'color_settings';

  ColorSettingsNotifier() : super(ColorSettings.defaultSettings()) {
    _loadSettings();
  }

  /// Carregar configurações salvas
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString != null) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        state = ColorSettings.fromJson(json);
      }
    } catch (e) {
      // Se falhar, mantém configuração padrão
      state = ColorSettings.defaultSettings();
    }
  }

  /// Salvar configurações
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(state.toJson());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      // Ignorar erro de salvamento
    }
  }

  /// Atualizar cor do passado
  Future<void> updatePastColor(Color color) async {
    state = state.copyWith(liquidPastColor: color);
    await _saveSettings();
  }

  /// Atualizar cor do presente
  Future<void> updatePresentColor(Color color) async {
    state = state.copyWith(liquidPresentColor: color);
    await _saveSettings();
  }

  /// Resetar para cores padrão
  Future<void> resetToDefault() async {
    state = ColorSettings.defaultSettings();
    await _saveSettings();
  }
}
