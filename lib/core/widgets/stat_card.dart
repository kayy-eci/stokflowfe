import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Ringkasan angka bergaya buku kas: label di kiri, angka besar rata kanan,
/// dipisah garis tipis. Tanpa gradien dan tanpa bayangan berwarna.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.supporting,
    this.icon,
    this.tint = 0,
  });

  final String label;
  final String value;
  final String? supporting;
  final IconData? icon;

  /// Diterima untuk kompatibilitas pemanggil lama; tidak lagi membedakan
  /// warna. Hierarki kini dibawa oleh ukuran dan weight, bukan warna.
  final int tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x3, horizontal: AppSpace.x4),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border.fromBorderSide(BorderSide(color: AppColors.line)),
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppColors.inkSoft),
                const SizedBox(width: AppSpace.x2),
              ],
              Expanded(
                child: Text(label, style: AppType.bodySmall),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.x2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppType.bigNumber,
          ),
          if (supporting != null) ...[
            const SizedBox(height: AppSpace.x1),
            Text(
              supporting!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppType.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Angka pendukung dalam satu baris ringkasan.
class MiniStat extends StatelessWidget {
  const MiniStat({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color = AppColors.primary,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Expanded diputuskan pemanggil. Jika widget ini ikut membungkus diri
    // dengan Expanded, dua ParentDataWidget bertumpuk pada satu render object
    // dan Flutter melempar "Incorrect use of ParentDataWidget".
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: AppType.number,
        ),
        const SizedBox(height: AppSpace.x1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: AppType.bodySmall,
        ),
      ],
    );
  }
}

/// Pemisah vertikal tipis untuk baris berisi dua [MiniStat].
class MiniStatDivider extends StatelessWidget {
  const MiniStatDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: AppSpace.x3),
      color: AppColors.line,
    );
  }
}

enum ChipTone { neutral, primary, success, warn, danger }

/// Badge status: selalu memuat teks, warna bukan satu-satunya penanda.
class StatusChip extends StatelessWidget {
  const StatusChip(this.text, {super.key, this.tone = ChipTone.neutral});

  final String text;
  final ChipTone tone;

  static (Color bg, Color fg) _colorsFor(ChipTone tone) => switch (tone) {
        ChipTone.neutral => (AppColors.surface, AppColors.inkSoft),
        ChipTone.primary => (AppColors.primarySoft, AppColors.primaryDeep),
        ChipTone.success => (AppColors.successSoft, AppColors.success),
        ChipTone.warn => (AppColors.warnSoft, AppColors.warn),
        ChipTone.danger => (AppColors.dangerSoft, AppColors.danger),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colorsFor(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.x2, vertical: AppSpace.x1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppType.family,
          fontSize: 12,
          height: 1.25,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}
