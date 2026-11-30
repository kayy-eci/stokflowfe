import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/owner_nav.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../data/reports_service.dart';
import '../../providers/owner_provider.dart';
import '../../providers/reports_provider.dart';

/// Home owner: ringkasan toko + pintu masuk ke produk, kategori, dan laporan.
class OwnerHomeScreen extends ConsumerStatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  ConsumerState<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends ConsumerState<OwnerHomeScreen> {
  RevenueSummary? _today;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final notifier = ref.read(ownerProvider.notifier);
      if (notifier.products.isEmpty && notifier.categories.isEmpty) {
        notifier.fetch();
      }
      _loadToday();
    });
  }

  /// Ringkasan hari ini memakai endpoint revenue dengan rentang satu hari.
  /// Gagal di sini tidak boleh mengganggu dashboard — kartu cukup tampil 0.
  Future<void> _loadToday() async {
    final today = formatTanggalQuery(DateTime.now());
    try {
      final r = await ref
          .read(reportsServiceProvider)
          .getRevenue(today, today);
      if (mounted) setState(() => _today = r);
    } catch (_) {
      // Biarkan 0; ini pelengkap dashboard, bukan syarat tampil.
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final owner = ref.watch(ownerProvider);
    final lowStockCount = owner.products.where((p) => p.isLowStock).length;

    return AppScreen(
      title: 'StokFlow',
      actions: [
        AppIconButton(
          icon: Icons.logout_rounded,
          tooltip: 'Keluar',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: () => ref.read(authProvider.notifier).logout(),
        ),
      ],
      bottomNavigationBar: const AppBottomNav(
        currentIndex: OwnerTab.home,
        items: ownerNavItems,
      ),
      child: RefreshIndicator(
        onRefresh: ref.read(ownerProvider.notifier).fetch,
        child: ListView(
          padding: AppPadding.page,
          children: [
            GreetingHeader(
              name: user?.name ?? 'Owner',
              detail: user?.email ?? 'Toko Anda',
              icon: Icons.storefront_rounded,
            ),
            const SizedBox(height: AppSpace.x6),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Produk aktif',
                    value: '${owner.products.length}',
                    icon: Icons.inventory_2_rounded,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: StatCard(
                    label: 'Kategori',
                    value: '${owner.categories.length}',
                    icon: Icons.category_rounded,
                    tint: 1,
                  ),
                ),
              ],
            ),
            AppPadding.gap,
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.x4,
                vertical: AppSpace.x3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MiniStat(
                      icon: Icons.warning_amber_rounded,
                      color:
                          lowStockCount > 0 ? AppColors.warn : AppColors.success,
                      label: 'Stok menipis',
                      value: '$lowStockCount',
                    ),
                  ),
                  const MiniStatDivider(),
                  Expanded(
                    child: MiniStat(
                      icon: Icons.verified_rounded,
                      color: AppColors.success,
                      label: 'Stok aman',
                      value: '${owner.products.length - lowStockCount}',
                    ),
                  ),
                ],
              ),
            ),
            AppPadding.gap,
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.x4,
                vertical: AppSpace.x3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MiniStat(
                      icon: Icons.payments_rounded,
                      color: AppColors.success,
                      label: 'Omzet hari ini',
                      value: formatRupiah(_today?.totalRevenue ?? 0),
                    ),
                  ),
                  const MiniStatDivider(),
                  Expanded(
                    child: MiniStat(
                      icon: Icons.receipt_long_rounded,
                      label: 'Transaksi hari ini',
                      value: '${_today?.totalOrders ?? 0}',
                    ),
                  ),
                ],
              ),
            ),
            AppPadding.sectionGap,

            const SectionHeader(title: 'Kelola toko'),
            AppListTile(
              leading: const IconBadge(icon: Icons.inventory_2_rounded),
              title: 'Produk',
              subtitle: 'Daftar, tambah, edit, dan nonaktifkan produk',
              trailing: const _Chevron(),
              onTap: () => context.go('/owner/products'),
            ),
            AppListTile(
              leading: const IconBadge(icon: Icons.category_rounded),
              title: 'Kategori',
              subtitle: 'Kelompokkan produk agar katalog rapi',
              trailing: const _Chevron(),
              onTap: () => context.go('/owner/categories'),
            ),
            AppListTile(
              leading: const IconBadge(icon: Icons.swap_vert_rounded),
              title: 'Stok',
              subtitle: 'Restock, koreksi, dan riwayat penyesuaian',
              trailing: const _Chevron(),
              onTap: () => context.go('/owner/stock'),
            ),
            AppListTile(
              leading: const IconBadge(icon: Icons.insights_rounded),
              title: 'Dashboard & Laporan',
              subtitle: 'Revenue, produk terlaris, margin, stok menipis',
              trailing: const _Chevron(),
              onTap: () => context.go('/owner/reports'),
            ),
            AppPadding.sectionGap,

            ElevatedButton.icon(
              onPressed: () => context.go('/owner/products/new'),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Tambah produk'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.chevron_right_rounded,
      size: 20,
      color: AppColors.inkFaint,
    );
  }
}
