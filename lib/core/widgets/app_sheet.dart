import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_screen.dart';

/// Bottom sheet seragam: pegangan, judul, padding yang sama di semua sheet.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget Function(BuildContext context) builder,
  bool includeBottomInset = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card,
    barrierColor: AppColors.ink.withValues(alpha: 0.4),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (context) => _AppSheet(
      title: title,
      subtitle: subtitle,
      includeBottomInset: includeBottomInset,
      child: builder(context),
    ),
  );
}

class _AppSheet extends StatelessWidget {
  const _AppSheet({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.includeBottomInset,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool includeBottomInset;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets.bottom;
    final padding = MediaQuery.of(context).padding.bottom;
    final bottom = includeBottomInset ? insets + padding : 0.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.x4,
                AppSpace.x3,
                AppSpace.x4,
                AppSpace.x4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.x4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title, style: AppType.headingSmall),
                            if (subtitle != null) ...[
                              const SizedBox(height: AppSpace.x1),
                              Text(subtitle!, style: AppType.bodySmall),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.x2),
                      AppIconButton(
                        icon: Icons.close_rounded,
                        tooltip: 'Tutup',
                        background: AppColors.surface,
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x4),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
