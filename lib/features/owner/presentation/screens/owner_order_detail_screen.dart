import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/state_view.dart';
import '../../data/models/order_detail_model.dart';
import '../../providers/reports_provider.dart';

/// Detail satu transaksi (semua staff) untuk owner: item, metode bayar,
/// uang diterima, dan kembalian.
class OwnerOrderDetailScreen extends ConsumerStatefulWidget {
  const OwnerOrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<OwnerOrderDetailScreen> createState() =>
      _OwnerOrderDetailScreenState();
}

class _OwnerOrderDetailScreenState
    extends ConsumerState<OwnerOrderDetailScreen> {
  OwnerOrderDetail? _order;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await ref
          .read(reportsServiceProvider)
          .getOrderDetail(widget.orderId);
      if (!mounted) return;
      setState(() => _order = detail);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is ApiException ? e.message : '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;

    return AppScreen(
      title: 'Order #${widget.orderId}',
      backTo: '/owner/reports',
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Segarkan',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: _load,
        ),
      ],
      child: StateView(
        isLoading: _loading,
        errorMessage: _error,
        onRetry: _load,
        child: order == null
            ? const SizedBox.shrink()
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: AppPadding.page,
                  children: [
                    // Ringkasan total — angka besar rata kanan, garis buku kas.
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.x4,
                        vertical: AppSpace.x4,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        border: Border(
                          bottom: BorderSide(color: AppColors.line),
                          top: BorderSide(color: AppColors.line),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total transaksi', style: AppType.bodySmall),
                          const SizedBox(height: AppSpace.x2),
                          Text(
                            formatRupiah(order.totalAmount),
                            textAlign: TextAlign.right,
                            style: AppType.bigNumber,
                          ),
                          const SizedBox(height: AppSpace.x1),
                          Text(
                            '${order.items.length} item • ${order.staffName}',
                            textAlign: TextAlign.right,
                            style: AppType.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppPadding.sectionGap,

                    const SectionHeader(title: 'Pembayaran'),
                    AppCard(
                      child: Column(
                        children: [
                          InfoRow(
                            label: 'Metode bayar',
                            value: order.paymentMethod.label,
                          ),
                          if (order.cashReceived != null) ...[
                            const Divider(height: AppSpace.x6),
                            InfoRow(
                              label: 'Uang diterima',
                              value: formatRupiah(order.cashReceived!),
                            ),
                            const Divider(height: AppSpace.x6),
                            InfoRow(
                              label: 'Kembalian',
                              value: formatRupiah(order.change ?? 0),
                              valueColor: AppColors.success,
                            ),
                          ],
                          const Divider(height: AppSpace.x6),
                          InfoRow(
                            label: 'Waktu',
                            value: formatTanggal(order.createdAt),
                          ),
                          const Divider(height: AppSpace.x6),
                          const InfoRow(label: 'Status', value: 'Lunas'),
                        ],
                      ),
                    ),
                    AppPadding.sectionGap,

                    const SectionHeader(title: 'Item transaksi'),
                    AppCard(
                      child: order.items.isEmpty
                          ? const InlineEmpty(
                              'Transaksi ini tidak punya rincian item.',
                            )
                          : Column(
                              children: [
                                for (var i = 0;
                                    i < order.items.length;
                                    i++) ...[
                                  if (i > 0)
                                    const Divider(height: AppSpace.x6),
                                  _ItemRow(item: order.items[i]),
                                ],
                              ],
                            ),
                    ),
                    AppPadding.sectionGap,
                    OutlinedButton(
                      onPressed: () => context.go('/owner/reports'),
                      child: const Text('Kembali ke laporan'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final OwnerOrderItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${item.quantity} × ${formatRupiah(item.unitPrice)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.x2),
        Text(
          formatRupiah(item.subtotal),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
