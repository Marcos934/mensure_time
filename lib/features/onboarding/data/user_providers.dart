import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_model.dart';
import 'user_repository.dart';

/// Provider do repositório de usuário
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

/// Provider para verificar se o onboarding foi concluído
final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final repository = ref.watch(userRepositoryProvider);
  return await repository.isOnboardingCompleted();
});

/// Provider para os dados do usuário
final userDataProvider = FutureProvider<UserModel?>((ref) async {
  final repository = ref.watch(userRepositoryProvider);
  return await repository.loadUserData();
});

/// Notifier para gerenciar o estado do usuário
class UserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final UserRepository _repository;

  UserNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.loadUserData();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Salva os dados do usuário
  Future<void> saveUser(UserModel user) async {
    try {
      await _repository.saveUserData(user);
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Limpa os dados do usuário
  Future<void> clearUser() async {
    try {
      await _repository.clearAllData();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Recarrega os dados
  Future<void> reload() async {
    await _loadUser();
  }
}

/// Provider do UserNotifier
final userNotifierProvider =
    StateNotifierProvider<UserNotifier, AsyncValue<UserModel?>>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UserNotifier(repository);
});
