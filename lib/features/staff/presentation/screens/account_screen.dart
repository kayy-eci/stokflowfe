import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/staff_nav.dart';
import '../../../auth/providers/auth_provider.dart';

/// Halaman akun staff: profil read-only + logout.
/// Staff tidak bisa mengubah data akunnya; akun dibuat dan dikelola owner.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    return AppScreen(
      title: 'Akun',
      backTo: '/staff/home',
      bottomNavigationBar: const AppBottomNav(
        currentIndex: StaffTab.home,
        items: staffNavItems,
      ),
      child: ListView(
        padding: AppPadding.page,
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpace.x4),
            child: Row(
              children: [
                Container(
                  height: 54,
                  width: 54,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.primaryDeep,
                    size: 27,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user?.name ?? 'Staff',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpace.x2),
                      const StatusChip('Staff', tone: ChipTone.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppPadding.sectionGap,

          const SectionHeader(title: 'Data akun'),
          AppCard(
            child: Column(
              children: [
                InfoRow(label: 'Nama', value: user?.name ?? '-'),
                const Divider(height: AppSpace.x6),
                InfoRow(label: 'Email', value: user?.email ?? '-'),
                const Divider(height: AppSpace.x6),
                const InfoRow(label: 'Peran', value: 'Staff'),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.x2),
          Text(
            'Data akun hanya bisa diubah oleh owner toko.',
            style: Theme.of(context).textTheme.bodySmall,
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
}
