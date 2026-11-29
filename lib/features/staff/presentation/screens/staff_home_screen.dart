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
import '../../../../core/widgets/product_thumb.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/staff_nav.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/staff_provider.dart';

class StaffHomeScreen extends ConsumerStatefulWidget {
  const StaffHomeScreen({super.key});

  @override
  ConsumerState<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends ConsumerState<StaffHomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final n = ref.read(staffOrdersProvider.notifier);
      if (n.orders.isEmpty) n.fetch();
      // Katalog dipakai hanya untuk daftar "stok menipis" (read-only).
      final c = ref.read(catalogProvider.notifier);
      if (ref.read(catalogProvider).products.isEmpty) c.fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final orders = ref.watch(staffOrdersProvider);
    final cart = ref.watch(cartProvider);
    final catalog = ref.watch(catalogProvider);
    final lowStock = catalog.products.where((p) => p.isLowStock).toList();
    final today = orders.orders.where((o) {
      final d = o.createdAt;
      if (d == null) return false;
      final now = DateTime.now();
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();
    final todayTotal = today.fold<num>(0, (s, o) => s + o.totalAmount);

    return AppScreen(
      title: 'StokFlow',
      actions: [
        AppIconButton(
          icon: Icons.person_outline_rounded,
          tooltip: 'Akun',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: () => context.go('/staff/account'),
        ),
      ],
      bottomNavigationBar: const AppBottomNav(
        currentIndex: StaffTab.home,
        items: staffNavItems,
      ),
      child: RefreshIndicator(
        onRefresh: ref.read(staffOrdersProvider.notifier).fetch,
        child: ListView(
          padding: AppPadding.page,
          children: [
            GreetingHeader(
              name: user?.name ?? 'Staff',
              detail: user?.email ?? 'Kasir toko',
              icon: Icons.point_of_sale_rounded,
            ),
            const SizedBox(height: AppSpace.x6),

            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.x4,
                vertical: AppSpace.x3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MiniStat(
                      icon: Icons.shopping_bag_rounded,
                      label: 'Transaksi hari ini',
                      value: '${today.length}',
                    ),
                  ),
                  const MiniStatDivider(),
                  Expanded(
                    child: MiniStat(
                      icon: Icons.payments_rounded,
                      color: AppColors.success,
                      label: 'Omzet hari ini',
                      value: formatRupiah(todayTotal),
                    ),
                  ),
                ],
              ),
            ),
            AppPadding.sectionGap,

            FeatureCard(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Mulai transaksi',
              subtitle: 'Pilih produk dan proses pembayaran',
              onTap: () => context.go('/staff/catalog'),
            ),
            AppPadding.gap,
            AppListTile(
              leading: const IconBadge(icon: Icons.receipt_long_rounded),
              title: 'Riwayat transaksi',
              subtitle: 'Lihat transaksi yang pernah Anda buat',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.inkFaint,
              ),
              onTap: () => context.go('/staff/orders'),
            ),

            if (cart.count > 0) ...[
              AppPadding.gap,
              OutlinedButton.icon(
                onPressed: () => context.go('/staff/cart'),
                icon: const Icon(Icons.shopping_cart_rounded, size: 19),
                label: Text('Lanjutkan keranjang (${cart.count})'),
              ),
            ],
            AppPadding.sectionGap,

            const SectionHeader(title: 'Stok menipis'),
            AppCard(
              child: lowStock.isEmpty
                  ? InlineEmpty(
                      catalog.products.isEmpty
                          ? 'Memuat katalog…'
                          : 'Semua stok aman.',
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < lowStock.length; i++) ...[
                          if (i > 0) const Divider(height: AppSpace.x4),
                          Row(
                            children: [
                              ProductThumb(
                                label: lowStock[i].name,
                                seed: lowStock[i].sku,
                                imageUrl: lowStock[i].imageUrl,
                                size: 38,
                              ),
                              const SizedBox(width: AppSpace.x3),
                              Expanded(
                                child: Text(
                                  lowStock[i].name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpace.x2),
                              StatusChip(
                                '${lowStock[i].stockQty} tersisa',
                                tone: lowStock[i].isOutOfStock
                                    ? ChipTone.danger
                                    : ChipTone.warn,
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpace.x3),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Info saja — perubahan stok hanya bisa dilakukan owner.',
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.4,
                              color: AppColors.inkFaint,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            AppPadding.sectionGap,

            OutlinedButton.icon(
              onPressed: () => context.go('/staff/account'),
              icon: const Icon(Icons.person_outline_rounded, size: 18),
              label: const Text('Akun & keluar'),
            ),
          ],
        ),
      ),
    );
  }
}
