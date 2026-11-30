import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/csv.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/owner_nav.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/state_view.dart';
import '../../data/models/product_model.dart';
import '../../data/reports_service.dart';
import '../../providers/reports_provider.dart';

/// Dashboard owner: ringkasan revenue, produk terlaris, margin,
/// stok menipis, dan riwayat transaksi semua staff.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  /// null = semua staff.
  int? _staffFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reportsProvider.notifier).fetch());
  }

  /// Satu CSV berisi semua bagian laporan, dipisah baris kosong.
  /// Angka ditulis apa adanya (bukan "Rp12.500") supaya bisa dijumlahkan
  /// di Excel.
  String _buildReportCsv() {
    final r = ref.read(reportsProvider);
    final n = ref.read(reportsProvider.notifier);
    final out = StringBuffer();
    out.writeln('Laporan StokFlow');
    out.writeln(
      'Periode,${formatTanggalQuery(n.start)},${formatTanggalQuery(n.end)}',
    );
    out.writeln();
    out.writeln('Ringkasan');
    out.write(buildCsv(
      ['Total revenue', 'Total transaksi', 'Stok menipis'],
      [
        [
          r.revenue?.totalRevenue ?? 0,
          r.revenue?.totalOrders ?? 0,
          r.lowStock.length,
        ]
      ],
    ));
    out.writeln();
    out.writeln('Produk terlaris');
    out.write(buildCsv(
      ['Produk', 'Terjual', 'Revenue'],
      [for (final t in r.topProducts) [t.name, t.totalSold, t.totalRevenue]],
    ));
    out.writeln();
    out.writeln('Margin per produk');
    out.write(buildCsv(
      ['Produk', 'Terjual', 'Revenue', 'Modal', 'Margin'],
      [
        for (final m in r.margins)
          [m.name, m.totalSold, m.totalRevenue, m.totalCost, m.totalMargin],
      ],
    ));
    out.writeln();
    out.writeln('Stok menipis');
    out.write(buildCsv(
      ['SKU', 'Produk', 'Stok', 'Batas'],
      [
        for (final p in r.lowStock)
          [p.sku, p.name, p.stockQty, p.lowStockThreshold],
      ],
    ));
    out.writeln();
    out.writeln('Transaksi');
    out.write(buildCsv(
      ['Order', 'Staff', 'Waktu', 'Total'],
      [
        for (final o in r.orders)
          [o.id, o.staffName, formatTanggal(o.createdAt), o.totalAmount],
      ],
    ));
    return out.toString();
  }

  Future<void> _exportCsv() async {
    await Clipboard.setData(ClipboardData(text: _buildReportCsv()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('CSV laporan disalin — tempel ke Excel atau Sheets'),
      ),
    );
  }

  Future<void> _pickRange() async {
    final n = ref.read(reportsProvider.notifier);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: DateTimeRange(start: n.start, end: n.end),
    );
    if (range != null) {
      await n.setRange(range.start, range.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(reportsProvider);
    final n = ref.read(reportsProvider.notifier);
    final rev = r.revenue;

    // Pilihan staff diambil dari transaksi periode ini saja.
    final staffNames = <(int, String)>[];
    for (final o in r.orders) {
      if (!staffNames.any((s) => s.$1 == o.staffId)) {
        staffNames.add((o.staffId, o.staffName));
      }
    }
    final orders = _staffFilter == null
        ? r.orders
        : r.orders.where((o) => o.staffId == _staffFilter).toList();
    final ordersTotal = orders.fold<num>(0, (s, o) => s + o.totalAmount);

    return AppScreen(
      title: 'Laporan',
      actions: [
        AppIconButton(
          icon: Icons.file_download_outlined,
          tooltip: 'Export CSV',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: _exportCsv,
        ),
      ],
      bottomNavigationBar: const AppBottomNav(
        currentIndex: OwnerTab.reports,
        items: ownerNavItems,
      ),
      child: StateView(
        isLoading: r.loading && rev == null,
        errorMessage: r.hasError && rev == null ? r.error : null,
        onRetry: n.fetch,
        child: RefreshIndicator(
          onRefresh: n.fetch,
          child: ListView(
            padding: AppPadding.page,
            children: [
              // Periode aktif — diketuk untuk ganti rentang.
              AppListTile(
                leading: const IconBadge(
                  icon: Icons.event_rounded,
                  size: 40,
                  iconSize: 18,
                ),
                title:
                    '${formatTanggalQuery(n.start)} — ${formatTanggalQuery(n.end)}',
                subtitle: 'Ketuk untuk ganti periode',
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.inkFaint,
                ),
                onTap: _pickRange,
              ),
              AppPadding.gap,

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Total revenue',
                      value: formatRupiah(rev?.totalRevenue ?? 0),
                      supporting: '${rev?.totalOrders ?? 0} transaksi',
                      icon: Icons.payments_rounded,
                    ),
                  ),
                  const SizedBox(width: AppSpace.x3),
                  Expanded(
                    child: StatCard(
                      label: 'Stok menipis',
                      value: '${r.lowStock.length}',
                      supporting: 'perlu restock',
                      icon: Icons.warning_amber_rounded,
                      tint: 1,
                    ),
                  ),
                ],
              ),
              AppPadding.sectionGap,

              const SectionHeader(title: 'Stok menipis'),
              AppCard(
                child: r.lowStock.isEmpty
                    ? const InlineEmpty('Semua stok aman.')
                    : Column(
                        children: [
                          for (var i = 0; i < r.lowStock.length; i++) ...[
                            if (i > 0) const Divider(height: AppSpace.x6),
                            _LowStockRow(product: r.lowStock[i]),
                          ],
                        ],
                      ),
              ),
              AppPadding.sectionGap,

              const SectionHeader(title: 'Produk terlaris'),
              AppCard(
                child: r.topProducts.isEmpty
                    ? const InlineEmpty('Belum ada penjualan di periode ini.')
                    : Column(
                        children: [
                          for (var i = 0; i < r.topProducts.length; i++) ...[
                            if (i > 0) const Divider(height: AppSpace.x6),
                            _RankRow(
                              rank: i + 1,
                              title: r.topProducts[i].name,
                              subtitle: '${r.topProducts[i].totalSold} terjual',
                              trailing:
                                  formatRupiah(r.topProducts[i].totalRevenue),
                            ),
                          ],
                        ],
                      ),
              ),
              AppPadding.sectionGap,

              const SectionHeader(title: 'Margin per produk'),
              AppCard(
                child: r.margins.isEmpty
                    ? const InlineEmpty('Belum ada data margin.')
                    : Column(
                        children: [
                          for (var i = 0; i < r.margins.length; i++) ...[
                            if (i > 0) const Divider(height: AppSpace.x6),
                            _RankRow(
                              rank: i + 1,
                              title: r.margins[i].name,
                              subtitle:
                                  'Revenue ${formatRupiah(r.margins[i].totalRevenue)} • Modal ${formatRupiah(r.margins[i].totalCost)}',
                              trailing:
                                  formatRupiah(r.margins[i].totalMargin),
                              trailingColor: AppColors.success,
                            ),
                          ],
                        ],
                      ),
              ),
              AppPadding.sectionGap,

              const SectionHeader(title: 'Transaksi semua staff'),
              if (staffNames.isNotEmpty) ...[
                AppFilterBar(
                  padding: EdgeInsets.zero,
                  children: [
                    AppFilterChip(
                      label: 'Semua staff',
                      selected: _staffFilter == null,
                      onTap: () => setState(() => _staffFilter = null),
                    ),
                    for (final s in staffNames)
                      AppFilterChip(
                        label: s.$2,
                        selected: _staffFilter == s.$1,
                        onTap: () => setState(() => _staffFilter = s.$1),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.x3),
              ],
              AppCard(
                child: orders.isEmpty
                    ? InlineEmpty(
                        _staffFilter == null
                            ? 'Belum ada transaksi.'
                            : 'Staff ini belum punya transaksi di periode ini.',
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < orders.length; i++) ...[
                            if (i > 0) const Divider(height: AppSpace.x6),
                            _OrderRow(
                              order: orders[i],
                              onTap: () => context.go(
                                '/owner/orders/${orders[i].id}',
                              ),
                            ),
                          ],
                          const Divider(height: AppSpace.x6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Total ${orders.length} transaksi',
                                  style:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                formatRupiah(ordersTotal),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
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

class _LowStockRow extends StatelessWidget {
  const _LowStockRow({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final isOut = product.isOutOfStock;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                product.name,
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
                'SKU ${product.sku}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.x3),
        Text(
          '${product.stockQty} / ${product.lowStockThreshold}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.danger,
          ),
        ),
        const SizedBox(width: AppSpace.x2),
        StatusChip(
          isOut ? 'Habis' : 'Menipis',
          tone: isOut ? ChipTone.danger : ChipTone.warn,
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.trailingColor = AppColors.ink,
  });

  final int rank;
  final String title;
  final String subtitle;
  final String trailing;
  final Color trailingColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 26,
          width: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: rank <= 3 ? AppColors.primarySoft : AppColors.field,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$rank',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: rank <= 3 ? AppColors.primary : AppColors.inkSoft,
            ),
          ),
        ),
        const SizedBox(width: AppSpace.x3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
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
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.x2),
        Text(
          trailing,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: trailingColor,
          ),
        ),
      ],
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, this.onTap});

  final OrderSummary order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Row(
        children: [
          const IconBadge(
            icon: Icons.receipt_long_rounded,
            size: 38,
            radius: 12,
            iconSize: 18,
            color: AppColors.success,
            background: AppColors.successSoft,
          ),
          const SizedBox(width: AppSpace.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Order #${order.id} • ${order.staffName}',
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
                  formatTanggal(order.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.x2),
          Text(
            formatRupiah(order.totalAmount),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
