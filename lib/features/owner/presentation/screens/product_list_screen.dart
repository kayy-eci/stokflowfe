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

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(ownerProvider.notifier).fetch());
  }

  Future<void> _confirmDeactivate(ProductModel p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nonaktifkan produk?'),
        content: Text(
          'Produk "${p.name}" tidak akan tampil di katalog staff. Data tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final saved = await ref.read(ownerProvider.notifier).deactivate(p.id);
      if (saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk dinonaktifkan')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(ownerProvider).error ?? 'Gagal menonaktifkan',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(ownerProvider);
    final notifier = ref.read(ownerProvider.notifier);
    final list = owner.filteredProducts;

    return AppScreen(
      title: 'Produk',
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Segarkan',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: notifier.fetch,
        ),
      ],
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah produk',
        onPressed: () => context.go('/owner/products/new'),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: const AppBottomNav(
        currentIndex: OwnerTab.products,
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
            child: TextField(
              onChanged: notifier.setQuery,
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
                selected: owner.categoryFilter == null,
                onTap: () => notifier.setCategoryFilter(null),
              ),
              for (final c in owner.categories)
                AppFilterChip(
                  label: c.name,
                  selected: owner.categoryFilter == c.id,
                  onTap: () => notifier.setCategoryFilter(c.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.x3),
          Expanded(
            child: StateView(
              isLoading: owner.loading && owner.products.isEmpty,
              isEmpty: list.isEmpty,
              emptyIcon: Icons.inventory_2_outlined,
              emptyMessage: owner.products.isEmpty
                  ? 'Belum ada produk. Tambah produk pertama lewat tombol + di bawah.'
                  : 'Tidak ada produk yang cocok dengan filter.',
              errorMessage:
                  owner.hasError && owner.products.isEmpty ? owner.error : null,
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
                    final cat = owner.categoryName(p.categoryId);
                    final out = p.isOutOfStock;
                    final low = p.isLowStock;

                    return LedgerRow(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.x4,
                        vertical: AppSpace.x3,
                      ),
                      onTap: () => context.go('/owner/products/${p.id}'),
                      child: Row(
                          children: [
                            ProductThumb(
                              label: p.name,
                              seed: p.sku,
                              imageUrl: p.imageUrl,
                              size: 54,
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
                                          p.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 15,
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
                                                : 'Tersedia',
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
                                    '${p.sku} • ${cat ?? 'Tanpa kategori'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Text(
                                        formatRupiah(p.sellPrice),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpace.x2),
                                      Text(
                                        '• Stok ${p.stockQty}',
                                        style:
                                            Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Opsi produk',
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                size: 20,
                                color: AppColors.inkFaint,
                              ),
                              onSelected: (v) {
                                if (v == 'detail') {
                                  context.go('/owner/products/${p.id}');
                                }
                                if (v == 'edit') {
                                  context.go('/owner/products/${p.id}/edit');
                                }
                                if (v == 'deactivate') {
                                  _confirmDeactivate(p);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'detail',
                                  child: Text('Detail'),
                                ),
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'deactivate',
                                  child: Text('Nonaktifkan'),
                                ),
                              ],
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
