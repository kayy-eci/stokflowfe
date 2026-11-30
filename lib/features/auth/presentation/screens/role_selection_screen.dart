import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

/// Pemilih peran setelah onboarding. Owner memakai akun yang ia daftarkan
/// sendiri; staff hanya bisa masuk dengan akun yang dibuat owner.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Pilih peran'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.x6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Bagaimana Anda akan memakai StokFlow?',
                    style: AppType.headingLarge,
                  ),
                  const SizedBox(height: AppSpace.x2),
                  Text(
                    'Pilih peran untuk membuka halaman masuk yang sesuai.',
                    style: AppType.bodyMedium,
                  ),
                  const SizedBox(height: AppSpace.x8),
                  _RoleCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Owner',
                    description:
                        'Kelola produk, stok, laporan, dan staff toko. Bisa daftar akun baru.',
                    onTap: () => context.go('/login?role=owner'),
                  ),
                  const SizedBox(height: AppSpace.x4),
                  _RoleCard(
                    icon: Icons.point_of_sale_outlined,
                    title: 'Staff',
                    description:
                        'Layani transaksi di kasir. Akun dibuat oleh owner, tanpa pendaftaran.',
                    onTap: () => context.go('/login?role=staff'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpace.x4),
          decoration: const BoxDecoration(
            border: Border.fromBorderSide(BorderSide(color: AppColors.line)),
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                width: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: AppSpace.x4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppType.headingSmall),
                    const SizedBox(height: AppSpace.x1),
                    Text(description, style: AppType.bodySmall),
                    const SizedBox(height: AppSpace.x3),
                    Text(
                      'Lanjut masuk',
                      style: AppType.label.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
