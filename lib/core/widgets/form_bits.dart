import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Label nyata di atas field — placeholder tidak dipakai sebagai label.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x2),
      child: Text(text, style: AppType.label),
    );
  }
}

/// Banner galat: ikon + teks yang menyebut masalah dan langkah berikutnya.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.x3),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        border: const Border.fromBorderSide(BorderSide(color: AppColors.danger)),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, size: 20, color: AppColors.danger),
          const SizedBox(width: AppSpace.x2),
          Expanded(
            child: Text(
              message,
              style: AppType.bodyMedium.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

/// Spinner di dalam tombol saat memproses — tinggi tombol tidak berubah.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
    );
  }
}
