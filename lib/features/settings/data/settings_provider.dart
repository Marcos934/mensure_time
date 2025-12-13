import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_model.dart';
import 'settings_repository.dart';

/// Provider do repositório de configurações
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

/// Notifier para gerenciar o estado das configurações
class SettingsNotifier extends StateNotifier<AsyncValue<SettingsModel>> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadSettings();
  }

  /// Carrega as configurações
  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await _repository.loadSettings();
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Atualiza as configurações
  Future<void> updateSettings(SettingsModel settings) async {
    final previousState = state;
    state = AsyncValue.data(settings);

    try {
      await _repository.saveSettings(settings);
    } catch (e, stack) {
      state = previousState;
      state = AsyncValue.error(e, stack);
    }
  }

  /// Atualiza formato de data
  Future<void> updateDateFormat(String dateFormat) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(dateFormat: dateFormat));
    }
  }

  /// Atualiza velocidade de animação
  Future<void> updateAnimationSpeed(String speed) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(animationSpeed: speed));
    }
  }

  /// Atualiza feedback tátil
  Future<void> updateHapticFeedback(bool enabled) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(hapticFeedbackEnabled: enabled));
    }
  }

  /// Atualiza idioma
  Future<void> updateLanguage(String languageCode) async {
    final currentSettings = state.value;
    if (currentSettings != null) {
      await updateSettings(currentSettings.copyWith(languageCode: languageCode));
    }
  }

  /// Reseta as configurações para valores padrão
  Future<void> resetToDefaults() async {
    try {
      await _repository.resetSettings();
      state = const AsyncValue.data(SettingsModel.defaultSettings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// Provider do estado das configurações
final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, AsyncValue<SettingsModel>>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repository);
});
