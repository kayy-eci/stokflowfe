import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

/// Kerangka layar: lebar konten dibatasi 480 px dan ditengah di layar
/// lebar (Edge), AppBar rata kiri, tombol kembali seragam.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.backTo,
    this.showBack = false,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.bottom,
    this.resizeToAvoidBottomInset,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final String? backTo;
  final bool showBack;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final PreferredSizeWidget? bottom;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final hasBack = backTo != null || showBack;

    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: false,
        leadingWidth: hasBack ? 60 : null,
        leading: hasBack
            ? AppBackButton(
                onTap: backTo != null ? () => context.go(backTo!) : () => context.pop(),
              )
            : null,
        actions: [
          ...actions,
          if (actions.isNotEmpty) const SizedBox(width: AppSpace.x3),
        ],
        bottom: bottom,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
          child: child,
        ),
      ),
      bottomNavigationBar: bottomNavigationBar == null
          ? null
          // Center memberi constraint tinggi 0 ke body Scaffold saat nav
          // dibungkus, sehingga Column + Expanded pada halaman kolaps.
          // Align heightFactor 1 mempertahankan tinggi nav dan tetap
          // menengahkan konten di layar lebar.
          : Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
                child: bottomNavigationBar,
              ),
            ),
      floatingActionButton: floatingActionButton,
    );
  }
}

/// Tombol ikon seragam 48×48 untuk AppBar.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.color = AppColors.ink,
    this.background = AppColors.surface,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: onTap == null ? background.withValues(alpha: 0.5) : background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: 48,
            width: 48,
            child: Icon(
              icon,
              size: 22,
              color: onTap == null ? AppColors.inkSoft : color,
            ),
          ),
        ),
      ),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpace.x2),
      child: AppIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: 'Kembali',
        onTap: onTap,
      ),
    );
  }
}
