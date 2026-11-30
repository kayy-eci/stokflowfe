import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/staff_nav.dart';
import '../../../../core/widgets/state_view.dart';
import '../../providers/staff_provider.dart';

class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  /// null = semua tanggal.
  DateTimeRange? _filterRange;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(staffOrdersProvider.notifier).fetch());
  }

  /// Bandingkan per tanggal saja (abaikan jam), dan rentang inklusif di
  /// kedua ujungnya — sama seperti laporan backend.
  bool _inRange(DateTime? value) {
    final range = _filterRange;
    if (range == null) return true;
    if (value == null) return false;
    final d = DateTime(value.year, value.month, value.day);
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _filterRange,
    );
    if (range != null) setState(() => _filterRange = range);
  }

  String get _rangeLabel {
    final range = _filterRange;
    if (range == null) return '';
    final start = formatTanggalQuery(range.start);
    final end = formatTanggalQuery(range.end);
    return start == end ? start : '$start — $end';
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(staffOrdersProvider);
    final n = ref.read(staffOrdersProvider.notifier);
    final list = s.orders.where((o) => _inRange(o.createdAt)).toList();
    final total = list.fold<num>(0, (sum, o) => sum + o.totalAmount);

    return AppScreen(
      title: 'Riwayat',
      actions: [
        AppIconButton(
          icon: _filterRange == null
              ? Icons.calendar_today_rounded
              : Icons.filter_alt_rounded,
          tooltip: 'Filter rentang tanggal',
          background:
              _filterRange == null ? AppColors.card : AppColors.primarySoft,
          color: _filterRange == null ? AppColors.inkSoft : AppColors.primary,
          onTap: _pickRange,
        ),
      ],
      bottomNavigationBar: const AppBottomNav(
        currentIndex: StaffTab.orders,
        items: staffNavItems,
      ),
      child: Column(
        children: [
          if (_filterRange != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.x4,
                AppSpace.x2,
                AppSpace.x4,
                0,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_rounded,
                    size: 15,
                    color: AppColors.inkFaint,
                  ),
                  const SizedBox(width: AppSpace.x2),
                  Expanded(
                    child: Text(
                      '$_rangeLabel • ${list.length} transaksi',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _filterRange = null),
                    child: const Text('Hapus'),
                  ),
                ],
              ),
            ),
          if (list.isNotEmpty && !s.loading)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.x4,
                AppSpace.x2,
                AppSpace.x4,
                AppSpace.x3,
              ),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.x4,
                  vertical: AppSpace.x3,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: MiniStatInline(
                        label: 'Total transaksi',
                        value: formatRupiah(total),
                      ),
                    ),
                    Container(width: 1, height: 32, color: AppColors.line),
                    Expanded(
                      child: MiniStatInline(
                        label: 'Jumlah order',
                        value: '${list.length}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: StateView(
              isLoading: s.loading && s.orders.isEmpty,
              isEmpty: list.isEmpty,
              emptyIcon: Icons.receipt_long_outlined,
              emptyMessage: _filterRange == null
                  ? 'Belum ada transaksi.'
                  : 'Tidak ada transaksi pada rentang itu.',
              errorMessage: s.hasError && s.orders.isEmpty ? s.error : null,
              onRetry: n.fetch,
              child: RefreshIndicator(
                onRefresh: n.fetch,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.x4,
                    0,
                    AppSpace.x4,
                    AppSpace.x8,
                  ),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final o = list[i];
                    return AppListTile(
                        onTap: () => context.go('/staff/orders/${o.id}'),
                        leading: const IconBadge(
                          icon: Icons.receipt_long_rounded,
                          size: 42,
                          iconSize: 20,
                        ),
                        title: 'Order #${o.id}',
                        subtitle: formatTanggal(o.createdAt),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatRupiah(o.totalAmount),
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: AppSpace.x1),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.inkFaint,
                            ),
                          ],
                        ),
                      );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dua angka berdampingan di dalam kartu ringkasan.
class MiniStatInline extends StatelessWidget {
  const MiniStatInline({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
        ),
      ],
    );
  }
}
