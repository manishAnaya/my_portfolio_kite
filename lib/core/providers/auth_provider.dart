import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/kite_api_client.dart';
import '../storage/auth_storage.dart';

// ── Auth State ────────────────────────────────────────────────────────────────

class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isLoggedIn = false,
    this.isLoading  = false,
    this.error,
  });

  AuthState copyWith({bool? isLoggedIn, bool? isLoading, String? error}) =>
      AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isLoading:  isLoading  ?? this.isLoading,
        error:      error,
      );
}

// ── Auth Notifier ─────────────────────────────────────────────────────────────

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final isLoggedIn = await ref.read(authStorageProvider).hasValidSession();
    return AuthState(isLoggedIn: isLoggedIn);
  }

  Future<void> loginWithRequestToken(String requestToken) async {
    state = const AsyncLoading();
    try {
      final client      = ref.read(kiteApiClientProvider);
      final authStorage = ref.read(authStorageProvider);

      final sessionData = await client.generateSession(requestToken);
      await authStorage.saveSession(
        accessToken: sessionData['access_token'] ?? '',
        userId:      sessionData['user_id']      ?? '',
        userName:    sessionData['user_name']    ?? '',
        email:       sessionData['email']        ?? '',
      );
      state = const AsyncData(AuthState(isLoggedIn: true));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(kiteApiClientProvider).invalidateSession();
    } catch (_) {}
    state = const AsyncData(AuthState(isLoggedIn: false));
  }
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
