import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Jarak isi halaman yang dipakai semua layar.
///
/// Sebelumnya tiap layar menulis `fromLTRB` sendiri dengan angka yang
/// berbeda-beda (x2/x4/x8 campur), sehingga konten "melompat" saat
/// berpindah tab. Semua halaman kini memakai konstanta ini.
abstract final class AppPadding {
  /// Isi halaman di bawah AppBar.
  static const page = EdgeInsets.fromLTRB(
    AppSpace.x4,
    AppSpace.x2,
    AppSpace.x4,
    AppSpace.x8,
  );

  /// Isi halaman yang langsung dimulai dengan kartu besar (tanpa judul).
  static const pageWide = EdgeInsets.fromLTRB(
    AppSpace.x4,
    AppSpace.x4,
    AppSpace.x4,
    AppSpace.x8,
  );

  /// Isi bottom sheet — pegangan & judul ditangani [showAppSheet].
  static const sheet = EdgeInsets.fromLTRB(
    AppSpace.x4,
    0,
    AppSpace.x4,
    AppSpace.x4,
  );

  /// Jarak antar kartu dalam satu bagian.
  static const gap = SizedBox(height: AppSpace.x3);

  /// Jarak antar bagian (antar `SectionHeader`).
  static const sectionGap = SizedBox(height: AppSpace.x6);
}
