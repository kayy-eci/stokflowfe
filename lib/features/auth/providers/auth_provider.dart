import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_service.dart';

const String authTokenKey = 'stokflow_auth_token';
const String authUserKey = 'stokflow_auth_user';

sealed class AuthState {}

final class AuthInitial extends AuthState {
  AuthInitial();
}

final class AuthLoading extends AuthState {
  AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  AuthAuthenticated(this.user);

  final AuthUser user;
}

final class AuthError extends AuthState {
  AuthError(this.message);

  final String message;
}

/// Notifier yang mengelola state autentikasi:
/// initial -> loading -> authenticated / error, plus logout & auto login.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this.authService, this.storage, this.apiClient);

  final AuthService authService;
  final FlutterSecureStorage storage;
  final ApiClient apiClient;

  AuthState _state = AuthInitial();
  AuthState get currentState => _state;

  bool get isAuthenticated => _state is AuthAuthenticated;

  AuthUser? get user =>
      _state is AuthAuthenticated ? (_state as AuthAuthenticated).user : null;

  String? get role => user?.role;

  void _set(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _set(AuthLoading());

    try {
      final session = await authService.login(email, password);
      await _saveSession(session);
      _set(AuthAuthenticated(session.user));
    } on ApiException catch (error) {
      _set(AuthError(error.message));
    } catch (_) {
      _set(AuthError('Tidak dapat menyambung ke server. Coba lagi.'));
    }
  }

  Future<void> register(String name, String email, String password) async {
    _set(AuthLoading());

    try {
      final session = await authService.register(name, email, password);
      await _saveSession(session);
      _set(AuthAuthenticated(session.user));
    } on ApiException catch (error) {
      _set(AuthError(error.message));
    } catch (_) {
      _set(AuthError('Gagal melakukan registrasi. Coba lagi.'));
    }
  }

  Future<void> logout() async {
    await storage.delete(key: authTokenKey);
    await storage.delete(key: authUserKey);
    _set(AuthInitial());
  }

  Future<void> tryAutoLogin() async {
    final token = await storage.read(key: authTokenKey);
    if (token == null) {
      _set(AuthInitial());
      return;
    }

    final userJson = await storage.read(key: authUserKey);
    if (userJson == null) {
      _set(AuthInitial());
      return;
    }

    try {
      final user = AuthUser.fromJson(
        Map<String, dynamic>.from(jsonDecode(userJson) as Map<String, dynamic>),
      );
      _set(AuthAuthenticated(user));
    } catch (_) {
      _set(AuthInitial());
    }
  }

  Future<void> _saveSession(AuthSession session) async {
    apiClient.setToken(session.token);
    await storage.write(key: authTokenKey, value: session.token);
    await storage.write(
      key: authUserKey,
      value: jsonEncode(session.user.toJson()),
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.read(apiClientProvider));
});

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final authProvider = ChangeNotifierProvider<AuthNotifier>((ref) {
  return AuthNotifier(
    ref.read(authServiceProvider),
    ref.read(secureStorageProvider),
    ref.read(apiClientProvider),
  );
});
