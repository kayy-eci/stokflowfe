import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_provider.dart';

/// Penanda bahwa onboarding pertama sudah diselesaikan.
const String onboardingSeenKey = 'stokflow_onboarding_seen';

/// Status onboarding yang dipakai router sebelum menentukan halaman awal.
///
/// `checking` true hanya selama membaca storage. Setelah itu router boleh
/// mengarahkan ke onboarding, pemilih peran, login, atau home.
class OnboardingNotifier extends ChangeNotifier {
  OnboardingNotifier(this.storage, {bool? seen})
      : _seen = seen ?? false,
        _checking = seen == null;

  final FlutterSecureStorage storage;

  bool _checking;
  bool _seen;

  bool get checking => _checking;
  bool get seen => _seen;

  Future<void> check() async {
    _checking = true;
    notifyListeners();
    try {
      final value = await storage.read(key: onboardingSeenKey);
      _seen = value == 'true';
    } catch (_) {
      // Storage gagal dibaca: tampilkan onboarding, bukan mengunci aplikasi.
      _seen = false;
    }
    _checking = false;
    notifyListeners();
  }

  /// Dipanggil setelah tombol terakhir onboarding ditekan.
  Future<void> finish() async {
    _seen = true;
    _checking = false;
    notifyListeners();
    try {
      await storage.write(key: onboardingSeenKey, value: 'true');
    } catch (_) {
      // Flag tetap berlaku untuk sesi ini walaupun storage tidak tersedia.
    }
  }
}

final onboardingProvider = ChangeNotifierProvider<OnboardingNotifier>((ref) {
  return OnboardingNotifier(ref.read(secureStorageProvider));
});
