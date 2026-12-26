// import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/models/auth_response.dart';
import '../../data/repositories/auth_repository_impl.dart';

final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(ref.watch(dioProvider)),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthResponse?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthResponse?> {
  late AuthRepositoryImpl _repository;

  @override
  Future<AuthResponse?> build() async {
    _repository = ref.read(authRepositoryProvider);

    final sessionExpiredNotifier = ref.watch(sessionExpiredNotifierProvider);
    void onSessionExpired() {
      if (state.value != null) {
        state = const AsyncData(null);
      }
    }

    sessionExpiredNotifier.addListener(onSessionExpired);
    ref.onDispose(() {
      sessionExpiredNotifier.removeListener(onSessionExpired);
    });

    return _repository.restoreSession();
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      return _repository.login(email: email, password: password);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _repository.register(name: name, email: email, password: password);
      return null;
    });
  }

  Future<void> logout() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _repository.logout();
      return null;
    });
  }

  Future<void> updateCurrentUserName(String newName) async {
    final current = state.value;
    if (current == null) return;
    await _repository.updateStoredName(newName);
    if (!ref.mounted) return;
    state = AsyncData(current.copyWith(name: newName));
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}
