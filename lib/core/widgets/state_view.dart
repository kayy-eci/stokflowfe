import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tampilan standar untuk loading, kosong, dan error.
///
/// Empty state mengarahkan tindakan berikutnya, error menyebut langkah
/// perbaikan, dan loading memakai bentuk yang sudah dikenal pengguna.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.child,
    this.isLoading = false,
    this.isEmpty = false,
    this.errorMessage,
    this.emptyMessage = 'Belum ada data',
    this.emptyIcon = Icons.inbox_outlined,
    this.onRetry,
  });

  final Widget child;
  final bool isLoading;
  final bool isEmpty;
  final String? errorMessage;
  final String emptyMessage;
  final IconData emptyIcon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: SizedBox(
          height: 28,
          width: 28,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      );
    }

    if (errorMessage != null) {
      return _Placeholder(
        icon: Icons.cloud_off_outlined,
        title: 'Gagal memuat data',
        message: errorMessage!,
        actionLabel: 'Coba lagi',
        action: onRetry,
      );
    }

    if (isEmpty) {
      return _Placeholder(
        icon: emptyIcon,
        title: 'Belum ada data',
        message: emptyMessage,
        actionLabel: 'Muat ulang',
        action: onRetry,
      );
    }

    return child;
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.x6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: AppColors.inkSoft),
            const SizedBox(height: AppSpace.x3),
            Text(title, textAlign: TextAlign.center, style: AppType.headingSmall),
            const SizedBox(height: AppSpace.x2),
            Text(message, textAlign: TextAlign.center, style: AppType.bodyMedium),
            if (action != null) ...[
              const SizedBox(height: AppSpace.x4),
              FilledButton(onPressed: action, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }
}
