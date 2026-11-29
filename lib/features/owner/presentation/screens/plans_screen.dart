import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/owner_nav.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/state_view.dart';
import '../../data/models/subscription_model.dart';
import '../../providers/subscription_provider.dart';
import 'payment_screen.dart';

/// Halaman Paket: status langganan aktif, daftar paket Pro, keuntungan,
/// dan riwayat pembayaran.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(subscriptionProvider.notifier).fetch());
  }

  Future<void> _buy(PlanModel plan) async {
    final paid = await showPaymentSheet(context, plan);
    if (paid == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran berhasil — paket Pro aktif')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(subscriptionProvider);
    final n = ref.read(subscriptionProvider.notifier);
    final active = s.active;

    return AppScreen(
      title: 'Paket & langganan',
      backTo: '/owner/more',
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Segarkan',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: n.fetch,
        ),
      ],
      bottomNavigationBar: const AppBottomNav(
        currentIndex: OwnerTab.more,
        items: ownerNavItems,
      ),
      child: StateView(
        isLoading: s.loading && s.plans.isEmpty,
        errorMessage: s.hasError && s.plans.isEmpty ? s.error : null,
        onRetry: n.fetch,
        child: RefreshIndicator(
          onRefresh: n.fetch,
          child: ListView(
            padding: AppPadding.page,
            children: [
              // Status langganan: baris buku kas, bukan kartu bergradien.
              Container(
                padding: const EdgeInsets.all(AppSpace.x4),
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border.fromBorderSide(BorderSide(color: AppColors.line)),
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusChip(
                      active != null ? 'Paket Pro' : 'Paket Gratis',
                      tone: active != null ? ChipTone.warn : ChipTone.neutral,
                    ),
                    const SizedBox(height: AppSpace.x3),
                    Text(
                      active != null ? active.planName : 'Fitur dasar',
                      style: AppType.headingMedium,
                    ),
                    const SizedBox(height: AppSpace.x1),
                    Text(
                      active != null
                          ? 'Aktif sampai ${formatTanggal(active.expiresAt)}'
                          : 'Upgrade untuk membuka laporan lengkap dan export.',
                      style: AppType.bodySmall,
                    ),
                  ],
                ),
              ),
              AppPadding.sectionGap,

              const SectionHeader(title: 'Pilih paket'),
              if (s.plans.isEmpty)
                const AppCard(
                  child: InlineEmpty('Belum ada paket yang tersedia.'),
                )
              else
                for (final plan in s.plans) ...[
                  AppCard(
                    padding: const EdgeInsets.all(AppSpace.x4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    plan.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${plan.durationDays} hari akses Pro',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(plan.price),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.x3),
                        FilledButton(
                          onPressed: () => _buy(plan),
                          child: const Text('Pilih paket ini'),
                        ),
                      ],
                    ),
                  ),
                  AppPadding.gap,
                ],
              AppPadding.sectionGap,

              const SectionHeader(title: 'Keuntungan Pro'),
              AppCard(
                child: const Column(
                  children: [
                    _Benefit('Filter rentang tanggal di laporan'),
                    _Benefit('Produk terlaris & margin per produk'),
                    _Benefit('Export CSV untuk analisis'),
                    _Benefit('Riwayat transaksi tanpa batas'),
                  ],
                ),
              ),
              AppPadding.sectionGap,

              const SectionHeader(title: 'Riwayat pembayaran'),
              AppCard(
                child: s.payments.isEmpty
                    ? const InlineEmpty('Belum ada pembayaran.')
                    : Column(
                        children: [
                          for (var i = 0; i < s.payments.length; i++) ...[
                            if (i > 0) const Divider(height: AppSpace.x6),
                            _PaymentRow(payment: s.payments[i]),
                          ],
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

class _Benefit extends StatelessWidget {
  const _Benefit(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x1),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 17,
            color: AppColors.success,
          ),
          const SizedBox(width: AppSpace.x2),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final PaymentModel payment;

  (String, ChipTone) get _status {
    return switch (payment.status) {
      'paid' => ('Lunas', ChipTone.success),
      'pending' => ('Menunggu', ChipTone.warn),
      'failed' => ('Gagal', ChipTone.danger),
      'expired' => ('Kedaluwarsa', ChipTone.neutral),
      _ => (payment.status, ChipTone.neutral),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (label, tone) = _status;
    return Row(
      children: [
        const IconBadge(
          icon: Icons.receipt_rounded,
          size: 38,
          radius: 12,
          iconSize: 18,
        ),
        const SizedBox(width: AppSpace.x3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                payment.planName ?? 'Paket',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatTanggal(payment.createdAt)} • ${PlanPaymentMethod.labelFor(payment.method)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.x2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatRupiah(payment.amount),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            StatusChip(label, tone: tone),
          ],
        ),
      ],
    );
  }
}
