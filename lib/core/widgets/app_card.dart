import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Permukaan pengelompokan: putih, garis tipis, radius kecil.
///
/// `design.md`: kartu hanya dipakai bila pengelompokan membantu, daftar
/// memakai baris bergaris. Tidak ada bayangan pada kartu biasa.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.x4),
    this.margin,
    this.onTap,
    this.radius = AppRadius.lg,
    this.color = AppColors.card,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double radius;
  final Color color;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border ?? const Border.fromBorderSide(BorderSide(color: AppColors.line)),
      ),
      child: child,
    );

    final wrapped = margin == null ? content : Padding(padding: margin!, child: content);
    if (onTap == null) return wrapped;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: wrapped,
      ),
    );
  }
}

/// Baris buku kas: tanpa kartu, tanpa bayangan, dipisah garis 1 px.
///
/// API sengaja sama dengan [AppCard] supaya layar daftar bisa berpindah
/// dari kartu ke baris tanpa mengubah isi barisnya.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpace.x4,
      vertical: AppSpace.x3,
    ),
    this.margin,
    this.onTap,
    this.radius = AppRadius.sm,
    this.color = AppColors.card,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double radius;
  final Color color;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: border ?? const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: child,
    );

    final wrapped = margin == null ? content : Padding(padding: margin!, child: content);
    if (onTap == null) return wrapped;

    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: wrapped),
    );
  }
}

/// Judul bagian: sentence case, tanpa label kapital dan tanpa hiasan.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x3),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppType.headingSmall)),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.x2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
