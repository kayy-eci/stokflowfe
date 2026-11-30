import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../../core/widgets/staff_nav.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../owner/data/models/product_model.dart';
import '../../providers/staff_provider.dart';
import 'quantity_sheet.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(catalogProvider.notifier).fetch());
  }

  Future<void> _pick(ProductModel product, int qty) async {
    final picked = await showQuantitySheet(context, product, qty);
    if (picked == null) return;
    ref.read(cartProvider.notifier).setQty(product, picked);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(catalogProvider.notifier);
    final list = catalog.filtered;

    return AppScreen(
      title: 'Katalog',
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Segarkan',
          background: AppColors.card,
          onTap: notifier.fetch,
        ),
        AppIconButton(
          icon: Icons.shopping_cart_outlined,
          tooltip: 'Keranjang',
          background: AppColors.card,
          color: cart.count > 0 ? AppColors.primary : AppColors.inkSoft,
          onTap: () => context.go('/staff/cart'),
        ),
      ],
      bottomNavigationBar: const AppBottomNav(
        currentIndex: StaffTab.catalog,
        items: staffNavItems,
      ),
      floatingActionButton: cart.count > 0
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/staff/cart'),
              icon: const Icon(Icons.shopping_cart_rounded, size: 20),
              label: Text('${cart.count} item • ${formatRupiah(cart.total)}'),
            )
          : null,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.x4,
              AppSpace.x2,
              AppSpace.x4,
              AppSpace.x3,
            ),
            child: TextField(
              onChanged: notifier.setQuery,
              decoration: const InputDecoration(
                hintText: 'Cari produk atau SKU',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
          ),
          AppFilterBar(
            children: [
              AppFilterChip(
                label: 'Semua',
                selected: catalog.categoryFilter == null,
                onTap: () => notifier.setCategoryFilter(null),
              ),
              for (final c in catalog.categories)
                AppFilterChip(
                  label: c.name,
                  selected: catalog.categoryFilter == c.id,
                  onTap: () => notifier.setCategoryFilter(c.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.x2),
          Expanded(
            child: StateView(
              isLoading: catalog.loading && catalog.products.isEmpty,
              isEmpty: list.isEmpty,
              emptyIcon: Icons.storefront_outlined,
              emptyMessage: catalog.products.isEmpty
                  ? 'Belum ada produk di katalog.'
                  : 'Tidak ada produk yang cocok dengan filter.',
              errorMessage: catalog.hasError && catalog.products.isEmpty
                  ? catalog.error
                  : null,
              onRetry: notifier.fetch,
              child: RefreshIndicator(
                onRefresh: notifier.fetch,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.x4,
                    0,
                    AppSpace.x4,
                    AppSpace.x8 * 2,
                  ),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final p = list[i];
                    final qty = cart.qtyOf(p.id);
                    final out = p.isOutOfStock;

                    // Baris buku kas: garis tipis antar produk, bukan kartu.
                    return DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        border: Border(bottom: BorderSide(color: AppColors.line)),
                      ),
                      child: InkWell(
                        onTap: out ? null : () => _pick(p, qty),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.x2,
                            vertical: AppSpace.x3,
                          ),
                          child: Row(
                            children: [
                              ProductThumb(
                                label: p.name,
                                seed: p.sku,
                                imageUrl: p.imageUrl,
                                size: 48,
                                radius: AppRadius.md,
                              ),
                              const SizedBox(width: AppSpace.x3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppType.headingSmall.copyWith(fontSize: 14),
                                    ),
                                    const SizedBox(height: AppSpace.x1),
                                    Text(
                                      '${p.sku} • Stok ${p.stockQty}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppType.bodySmall,
                                    ),
                                    const SizedBox(height: AppSpace.x1),
                                    Text(
                                      formatRupiah(p.sellPrice),
                                      style: AppType.number,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpace.x2),
                              if (out)
                                const StatusChip('Habis', tone: ChipTone.danger)
                              else if (p.isLowStock)
                                const StatusChip('Menipis', tone: ChipTone.warn)
                              else if (qty > 0)
                                StatusChip('$qty di keranjang', tone: ChipTone.primary),
                              const SizedBox(width: AppSpace.x2),
                              out
                                  ? const SizedBox(width: 48)
                                  : SizedBox(
                                      width: 48,
                                      height: 48,
                                      child: OutlinedButton(
                                        onPressed: () => _pick(p, qty),
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(48, 48),
                                        ),
                                        child: Text(
                                          qty > 0 ? '$qty' : '+',
                                          style: AppType.number.copyWith(fontSize: 16),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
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
