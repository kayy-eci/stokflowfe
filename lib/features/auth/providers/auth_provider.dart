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
  AuthNotifier(this.authService, this.storage, this.apiClient) {
    // Token expired / invalid di tengah sesi -> akhiri sesi.
    apiClient.onUnauthorized = () {
      logout();
    };
  }

  final AuthService authService;
  final FlutterSecureStorage storage;
  final ApiClient apiClient;

  AuthState _state = AuthInitial();
  AuthState get currentState => _state;

  /// true hanya selama membaca sesi dari storage. Router memakainya supaya
  /// splash tidak berpindah ke pilih peran sebelum auto login selesai.
  bool _restoring = false;
  bool get restoring => _restoring;

  bool get isAuthenticated => _state is AuthAuthenticated;

  AuthUser? get user =>
      _state is AuthAuthenticated ? (_state as AuthAuthenticated).user : null;

  String? get role => user?.role;

  void _set(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  /// [expectedRole] dipakai halaman masuk per peran. Akun owner tidak boleh
  /// masuk lewat pintu staff, dan sebaliknya. Pemeriksaan terjadi di sini,
  /// bukan hanya di UI, supaya tidak bisa dilewati lewat URL langsung.
  Future<void> login(
    String email,
    String password, {
    String? expectedRole,
  }) async {
    _set(AuthLoading());

    try {
      final session = await authService.login(email, password);
      if (expectedRole != null && session.user.role != expectedRole) {
        _set(AuthError(expectedRole == 'staff'
            ? 'Akun ini bukan akun staff. Masuk sebagai owner atau minta akun staff dari owner Anda.'
            : 'Akun ini bukan akun owner. Masuk sebagai staff.'));
        return;
      }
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
    apiClient.setToken(null);
    await storage.delete(key: authTokenKey);
    await storage.delete(key: authUserKey);
    _set(AuthInitial());
  }

  Future<void> tryAutoLogin() async {
    _restoring = true;
    notifyListeners();
    try {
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

      final AuthUser cached;
      try {
        cached = AuthUser.fromJson(
          Map<String, dynamic>.from(jsonDecode(userJson) as Map<String, dynamic>),
        );
      } catch (_) {
        _set(AuthInitial());
        return;
      }

      apiClient.setToken(token);
      _set(AuthAuthenticated(cached));

      // Segarkan data user dari GET /users/profile supaya role/email yang
      // tampil bukan cache lama. Kalau gagal (offline / 5xx), sesi tetap
      // jalan dengan cache — ini penyempurnaan, bukan syarat login.
      try {
        final fresh = await authService.fetchProfile();
        await _saveSession(AuthSession(user: fresh, token: token));
        _set(AuthAuthenticated(fresh));
      } on ApiException {
        // 401 sudah diakhiri lewat onUnauthorized; error lain biarkan cache.
      } catch (_) {
        // Offline: tetap pakai data cache.
      }
    } finally {
      _restoring = false;
      notifyListeners();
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
