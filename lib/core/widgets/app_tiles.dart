import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kotak ikon sederhana: Primary Tint, tanpa gradien.
/// Parameter `gradient` tetap diterima supaya pemanggil lama tidak putus,
/// tetapi diabaikan — desain tidak memperbolehkan gradien.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.background = AppColors.primarySoft,
    this.size = 44,
    this.radius = AppRadius.md,
    this.iconSize,
    this.gradient,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;
  final double radius;
  final double? iconSize;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, size: iconSize ?? size * 0.46, color: color),
    );
  }
}

/// Baris buku kas: garis tipis antar baris, bukan kartu berdiri sendiri.
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.titleTrailing,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpace.x3, horizontal: AppSpace.x4),
    this.dense = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? titleTrailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppType.family,
                  fontSize: dense ? 14 : 16,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (titleTrailing != null) ...[
              const SizedBox(width: AppSpace.x2),
              titleTrailing!,
            ],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpace.x1),
          Text(subtitle!, maxLines: dense ? 1 : 2, overflow: TextOverflow.ellipsis, style: AppType.bodySmall),
        ],
      ],
    );

    final row = Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: AppSpace.x3)],
        Expanded(child: text),
        if (trailing != null) ...[const SizedBox(width: AppSpace.x2), trailing!],
      ],
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: onTap == null
          ? Padding(padding: padding, child: row)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: row),
            ),
    );
  }
}

/// Chip filter — kapsul hanya dipakai untuk filter.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpace.x2),
      child: Material(
        color: selected ? AppColors.primary : AppColors.card,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.x4, vertical: AppSpace.x2),
            decoration: BoxDecoration(
              border: selected ? null : const Border.fromBorderSide(BorderSide(color: AppColors.line)),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppType.family,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppFilterBar extends StatelessWidget {
  const AppFilterBar({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: AppSpace.x4),
        children: [...children, const SizedBox(width: AppSpace.x2)],
      ),
    );
  }
}

/// Baris label–nilai: angka rata kanan dan tabular.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.ink,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: AppType.bodyMedium)),
          const SizedBox(width: AppSpace.x3),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: AppType.family,
                fontSize: emphasis ? 20 : 14,
                height: 1.35,
                fontWeight: emphasis ? FontWeight.w600 : FontWeight.w500,
                color: valueColor,
                fontFeatures: emphasis ? const [FontFeature.tabularFigures()] : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stepper jumlah — tombol 48 px, garis buku kas, angka tabular.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    this.height = 48,
    this.minWidth = 48,
  });

  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final double height;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(icon: Icons.remove_rounded, onTap: onDecrement, height: height),
        SizedBox(
          width: minWidth,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppType.number.copyWith(fontSize: 16),
          ),
        ),
        _StepButton(icon: Icons.add_rounded, onTap: onIncrement, height: height),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap, required this.height});

  final IconData icon;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          height: height,
          width: height,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? AppColors.inkSoft.withValues(alpha: 0.4) : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class InlineEmpty extends StatelessWidget {
  const InlineEmpty(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x3),
      child: Row(
        children: [
          const Icon(Icons.inbox_outlined, size: 18, color: AppColors.inkSoft),
          const SizedBox(width: AppSpace.x2),
          Expanded(child: Text(message, style: AppType.bodyMedium)),
        ],
      ),
    );
  }
}
