import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/owner_nav.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/owner_provider.dart';

/// Tab "Lainnya": profil, manajemen staff, paket, dan logout.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final owner = ref.watch(ownerProvider);
    final lowCount = owner.products.where((p) => p.isLowStock).length;

    return AppScreen(
      title: 'Lainnya',
      bottomNavigationBar: const AppBottomNav(
        currentIndex: OwnerTab.more,
        items: ownerNavItems,
      ),
      child: ListView(
        padding: AppPadding.page,
        children: [
          // Kartu identitas.
          AppCard(
            padding: const EdgeInsets.all(AppSpace.x4),
            child: Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: AppColors.primaryDeep,
                    size: 25,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user?.name ?? 'Owner',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpace.x2),
                      const StatusChip('Owner', tone: ChipTone.primary),
                    ],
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
                    icon: Icons.inventory_2_rounded,
                    label: 'Produk',
                    value: '${owner.products.length}',
                  ),
                ),
                const MiniStatDivider(),
                Expanded(
                  child: MiniStat(
                    icon: Icons.warning_amber_rounded,
                    color: lowCount > 0 ? AppColors.warn : AppColors.success,
                    label: 'Stok menipis',
                    value: '$lowCount',
                  ),
                ),
              ],
            ),
          ),
          AppPadding.sectionGap,

          const SectionHeader(title: 'Kelola'),
          AppListTile(
            leading: const IconBadge(icon: Icons.category_rounded),
            title: 'Kategori',
            subtitle: 'Kelompokkan produk agar katalog rapi',
            trailing: _chevron,
            onTap: () => context.go('/owner/categories'),
          ),
          AppListTile(
            leading: const IconBadge(icon: Icons.people_alt_rounded),
            title: 'Staff',
            subtitle: 'Daftar, tambah, dan atur akun kasir',
            trailing: _chevron,
            onTap: () => context.go('/owner/staff'),
          ),
          AppListTile(
            leading: const IconBadge(icon: Icons.swap_vert_rounded),
            title: 'Stok',
            subtitle: 'Restock dan koreksi stok produk',
            trailing: _chevron,
            onTap: () => context.go('/owner/stock'),
          ),
          AppPadding.sectionGap,

          const SectionHeader(title: 'Langganan'),
          AppListTile(
            leading: const IconBadge(
              icon: Icons.workspace_premium_rounded,
              color: AppColors.warn,
              background: AppColors.warnSoft,
            ),
            title: 'Paket & langganan',
            subtitle: 'Bandingkan Gratis vs Pro dan berlangganan',
            trailing: const StatusChip('Upgrade', tone: ChipTone.primary),
            onTap: () => context.go('/owner/plans'),
          ),
          AppPadding.sectionGap,

          OutlinedButton.icon(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: AppColors.danger,
            ),
            label: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  static const _chevron = Icon(
    Icons.chevron_right_rounded,
    size: 20,
    color: AppColors.inkFaint,
  );
}
