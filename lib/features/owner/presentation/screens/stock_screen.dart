import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/owner_nav.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/state_view.dart';
import '../../data/models/product_model.dart';
import '../../providers/owner_provider.dart';
import 'stock_adjustment_sheet.dart';

/// Manajemen stok: ringkasan, pencarian, filter menipis, dan aksi cepat
/// sesuaikan stok per produk.
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  bool _onlyLow = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(ownerProvider.notifier).fetch());
  }

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(ownerProvider);
    final n = ref.read(ownerProvider.notifier);
    final lowCount = owner.products.where((p) => p.isLowStock).length;
    final q = _query.trim().toLowerCase();
    final list = owner.products.where((p) {
      if (_onlyLow && !p.isLowStock) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q);
    }).toList();

    return AppScreen(
      title: 'Stok',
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
        currentIndex: OwnerTab.stock,
        items: ownerNavItems,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.x4,
              AppSpace.x2,
              AppSpace.x4,
              AppSpace.x3,
            ),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Total produk',
                    value: '${owner.products.length}',
                    icon: Icons.inventory_2_rounded,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: StatCard(
                    label: 'Stok menipis',
                    value: '$lowCount',
                    supporting: 'perlu restock',
                    icon: Icons.warning_amber_rounded,
                    tint: 1,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.x4,
              0,
              AppSpace.x4,
              AppSpace.x3,
            ),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari produk atau SKU',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.inkFaint,
                ),
              ),
            ),
          ),
          AppFilterBar(
            children: [
              AppFilterChip(
                label: 'Semua',
                selected: !_onlyLow,
                onTap: () => setState(() => _onlyLow = false),
              ),
              AppFilterChip(
                label: 'Menipis',
                selected: _onlyLow,
                onTap: () => setState(() => _onlyLow = true),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.x3),
          Expanded(
            child: StateView(
              isLoading: owner.loading && owner.products.isEmpty,
              isEmpty: list.isEmpty,
              emptyIcon: Icons.inventory_2_outlined,
              emptyMessage: q.isNotEmpty
                  ? 'Tidak ada produk yang cocok dengan pencarian.'
                  : _onlyLow
                      ? 'Semua stok aman.'
                      : 'Belum ada produk. Tambah produk dulu di tab Produk.',
              errorMessage:
                  owner.hasError && owner.products.isEmpty ? owner.error : null,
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
                  itemBuilder: (_, i) => _StockRow(
                    product: list[i],
                    onAdjust: () => showStockAdjustmentSheet(context, list[i]),
                    onOpen: () => context.go('/owner/products/${list[i].id}'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.product,
    required this.onAdjust,
    required this.onOpen,
  });

  final ProductModel product;
  final VoidCallback onAdjust;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final out = product.isOutOfStock;
    final low = product.isLowStock;

    return LedgerRow(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.x4,
        vertical: AppSpace.x3,
      ),
      onTap: onOpen,
      child: Row(
        children: [
          ProductThumb(
            label: product.name,
            seed: product.sku,
            imageUrl: product.imageUrl,
            size: 50,
          ),
          const SizedBox(width: AppSpace.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    StatusChip(
                      out
                          ? 'Habis'
                          : low
                              ? 'Menipis'
                              : 'Aman',
                      tone: out
                          ? ChipTone.danger
                          : low
                              ? ChipTone.warn
                              : ChipTone.success,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Stok ${product.stockQty} • min ${product.lowStockThreshold}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(product.sellPrice),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sesuaikan stok',
            icon: const Icon(
              Icons.swap_vert_rounded,
              size: 21,
              color: AppColors.primary,
            ),
            onPressed: onAdjust,
          ),
        ],
      ),
    );
  }
}
