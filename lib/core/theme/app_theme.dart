import 'package:flutter/material.dart';

/// Token visual Stokflow — satu sumber untuk seluruh aplikasi.
///
/// Nilai di sini mengikuti `design.md`: Biru Tinta, Kertas, Kuning Label,
/// IBM Plex Sans, radius kecil, dan garis buku kas. Jangan menambah warna
/// lepas di layar; pakai token ini supaya perubahan cukup di satu tempat.
abstract final class AppColors {
  /// Biru Tinta — identitas, tombol utama satu per layar, navigasi aktif.
  static const primary = Color(0xFF1F2F5C);

  /// Varian gelap dari Biru Tinta untuk teks di atas Primary Tint.
  static const primaryDeep = Color(0xFF162448);

  /// Info memakai biru yang lebih terang, bukan warna dekoratif.
  static const info = Color(0xFF2C5AA0);
  static const primaryLight = info;
  static const primarySoft = Color(0xFFE3E8F4);

  /// Kertas sebagai latar, Permukaan untuk teks dan input.
  static const surface = Color(0xFFF2F4F6);
  static const card = Color(0xFFFFFFFF);

  /// Input berlatar Permukaan dengan garis buku kas.
  static const field = Color(0xFFFFFFFF);
  static const line = Color(0xFFC9D2E0);

  /// Teks.
  static const ink = Color(0xFF14192B);
  static const inkSoft = Color(0xFF5B6478);
  static const inkFaint = Color(0xFF5B6478);

  /// Kuning Label — hanya penanda Pro dan sorotan total tagihan.
  /// Teks di atas kuning memakai [ink], bukan putih.
  static const accent = Color(0xFFF5C518);

  /// Status selalu disertai label teks, bukan warna saja.
  static const success = Color(0xFF1E7A4F);
  static const successSoft = Color(0xFFE7F2EB);
  static const warn = Color(0xFF9A5B0A);
  static const warnSoft = Color(0xFFFBF0DF);
  static const danger = Color(0xFFB3261E);
  static const dangerSoft = Color(0xFFFBE9E7);
}

/// Radius kecil dan konsisten. Tidak ada bentuk kapsul kecuali chip filter.
abstract final class AppRadius {
  static const sm = 4.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 12.0;
}

/// Skala jarak tunggal: 4/8/12/16/24/32.
abstract final class AppSpace {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
}

/// Lembar gaya teks. Angka nominal memakai tabular figures supaya
/// kolom harga bisa dijumlah ke bawah dengan mata.
abstract final class AppType {
  static const family = 'IBM Plex Sans';
  static const mono = 'IBM Plex Mono';

  static const tabular = FontFeature.tabularFigures();

  static const headingLarge = TextStyle(
    fontFamily: family,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const headingMedium = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const headingSmall = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const bodyLarge = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );
  static const bodyMedium = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );
  static const bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.inkSoft,
  );
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// Total tagihan dan angka ringkasan dashboard.
  static const bigNumber = TextStyle(
    fontFamily: family,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
    fontFeatures: [tabular],
  );

  /// Angka dalam baris buku kas — tabular dan rata kanan.
  static const number = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
    fontFeatures: [tabular],
  );
}

abstract final class AppTheme {
  /// Lebar konten maksimal di browser Edge dan layar lebar.
  static const double maxWidth = 480.0;

  static ThemeData get light {
    const fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      borderSide: BorderSide(color: AppColors.line),
    );
    const fieldFocused = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
    );
    const fieldError = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      borderSide: BorderSide(color: AppColors.danger, width: 1.5),
    );

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      surfaceTint: Colors.transparent,
      error: AppColors.danger,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      splashFactory: InkRipple.splashFactory,
      fontFamily: AppType.family,
      textTheme: const TextTheme(
        headlineLarge: AppType.headingLarge,
        headlineMedium: AppType.headingMedium,
        headlineSmall: AppType.headingSmall,
        titleLarge: AppType.headingSmall,
        titleMedium: AppType.headingSmall,
        titleSmall: AppType.label,
        bodyLarge: AppType.bodyLarge,
        bodyMedium: AppType.bodyMedium,
        bodySmall: AppType.bodySmall,
        labelLarge: AppType.label,
        labelMedium: AppType.label,
        labelSmall: AppType.bodySmall,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpace.x4,
        titleTextStyle: AppType.headingSmall,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primarySoft,
          disabledForegroundColor: AppColors.inkSoft,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.x4),
          textStyle: AppType.label,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primarySoft,
          disabledForegroundColor: AppColors.inkSoft,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          textStyle: AppType.label,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: AppColors.card,
          side: const BorderSide(color: AppColors.line),
          minimumSize: const Size.fromHeight(48),
          textStyle: AppType.label,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppType.label,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.x3, vertical: AppSpace.x3),
        hintStyle: AppType.bodySmall,
        labelStyle: AppType.bodyMedium,
        floatingLabelStyle: TextStyle(
          fontFamily: AppType.family,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
        errorStyle: TextStyle(
          fontFamily: AppType.family,
          fontSize: 12,
          color: AppColors.danger,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldFocused,
        errorBorder: fieldError,
        focusedErrorBorder: fieldError,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primarySoft,
        selectedColor: AppColors.primary,
        labelStyle: AppType.label,
        secondaryLabelStyle: const TextStyle(
          fontFamily: AppType.family,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.x3, vertical: AppSpace.x2),
        showCheckmark: false,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(
          fontFamily: AppType.family,
          fontSize: 14,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
        titleTextStyle: AppType.headingSmall,
        contentTextStyle: AppType.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: AppType.family,
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? AppColors.primary : AppColors.inkSoft,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: active ? AppColors.primary : AppColors.inkSoft,
          );
        }),
      ),
    );
  }
}
