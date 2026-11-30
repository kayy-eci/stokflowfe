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
import '../../../../core/widgets/product_thumb.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../data/models/product_model.dart';
import '../../data/models/stock_adjustment_model.dart';
import '../../providers/owner_provider.dart';
import 'stock_adjustment_sheet.dart';

/// Detail satu produk: data lengkap, margin per unit, dan riwayat
/// penyesuaian stok. Data produk dibaca dari list owner yang sudah ada.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool _loadingHistory = true;
  String? _historyError;
  List<StockAdjustment> _history = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final n = ref.read(ownerProvider.notifier);
    if (ref.read(ownerProvider).products.isEmpty) {
      await n.fetch();
    }
    setState(() {
      _loadingHistory = true;
      _historyError = null;
    });
    try {
      final list = await n.loadAdjustments(widget.productId);
      if (!mounted) return;
      setState(() => _history = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _historyError = e is ApiException
          ? e.message
          : 'Tidak dapat memuat riwayat stok.');
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  ProductModel? _findProduct() {
    for (final p in ref.read(ownerProvider).products) {
      if (p.id == widget.productId) return p;
    }
    return null;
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
    if (ok != true) return;
    final done = await ref.read(ownerProvider.notifier).deactivate(p.id);
    if (!mounted) return;
    if (done) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk dinonaktifkan')),
      );
      context.go('/owner/products');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(ownerProvider).error ?? 'Gagal menonaktifkan'),
        ),
      );
    }
  }

  Future<void> _adjust(ProductModel p) async {
    final ok = await showStockAdjustmentSheet(context, p);
    if (ok == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(ownerProvider);
    final p = _findProduct();

    return AppScreen(
      title: 'Detail produk',
      backTo: '/owner/products',
      actions: [
        if (p != null)
          PopupMenuButton<String>(
            tooltip: 'Opsi produk',
            icon: const Icon(Icons.more_vert_rounded, size: 21),
            onSelected: (v) {
              if (v == 'edit') {
                context.go('/owner/products/${p.id}/edit');
              }
              if (v == 'deactivate') {
                _confirmDeactivate(p);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'deactivate', child: Text('Nonaktifkan')),
            ],
          ),
      ],
      child: owner.loading && p == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.4))
          : p == null
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpace.x6),
                    child: Text(
                      'Produk tidak ditemukan.',
                      style: TextStyle(color: AppColors.inkSoft),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: AppPadding.page,
                    children: [
                      // Hero produk: foto besar + nama + harga jual.
                      AppCard(
                        padding: const EdgeInsets.all(AppSpace.x4),
                        child: Row(
                          children: [
                            ProductThumb(
                              label: p.name,
                              seed: p.sku,
                              imageUrl: p.imageUrl,
                              size: 72,
                              radius: AppRadius.md,
                            ),
                            const SizedBox(width: AppSpace.x4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    p.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'SKU ${p.sku}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpace.x2),
                                  Row(
                                    children: [
                                      Text(
                                        formatRupiah(p.sellPrice),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpace.x2),
                                      StatusChip(
                                        p.isOutOfStock
                                            ? 'Stok habis'
                                            : p.isLowStock
                                                ? 'Menipis'
                                                : 'Tersedia',
                                        tone: p.isOutOfStock
                                            ? ChipTone.danger
                                            : p.isLowStock
                                                ? ChipTone.warn
                                                : ChipTone.success,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppPadding.sectionGap,

                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              label: 'Stok saat ini',
                              value: '${p.stockQty}',
                              supporting: 'batas ${p.lowStockThreshold}',
                              icon: Icons.inventory_2_rounded,
                            ),
                          ),
                          const SizedBox(width: AppSpace.x3),
                          Expanded(
                            child: StatCard(
                              label: 'Margin per unit',
                              value: formatRupiah(p.sellPrice - p.costPrice),
                              supporting: 'modal ${formatRupiah(p.costPrice)}',
                              icon: Icons.trending_up_rounded,
                              tint: 1,
                            ),
                          ),
                        ],
                      ),
                      AppPadding.gap,
                      OutlinedButton.icon(
                        onPressed: () => _adjust(p),
                        icon: const Icon(Icons.swap_vert_rounded, size: 18),
                        label: const Text('Sesuaikan stok'),
                      ),
                      AppPadding.sectionGap,

                      const SectionHeader(title: 'Keterangan'),
                      AppCard(
                        child: Column(
                          children: [
                            InfoRow(
                              label: 'Harga modal',
                              value: formatRupiah(p.costPrice),
                            ),
                            const Divider(height: AppSpace.x6),
                            InfoRow(
                              label: 'Harga jual',
                              value: formatRupiah(p.sellPrice),
                            ),
                            const Divider(height: AppSpace.x6),
                            InfoRow(
                              label: 'Margin per unit',
                              value: formatRupiah(p.sellPrice - p.costPrice),
                              valueColor: AppColors.success,
                            ),
                            const Divider(height: AppSpace.x6),
                            InfoRow(
                              label: 'Kategori',
                              value: ref
                                      .read(ownerProvider.notifier)
                                      .categoryName(p.categoryId) ??
                                  'Tanpa kategori',
                            ),
                          ],
                        ),
                      ),
                      AppPadding.sectionGap,

                      const SectionHeader(title: 'Riwayat stok'),
                      AppCard(
                        child: _loadingHistory
                            ? const Padding(
                                padding:
                                    EdgeInsets.symmetric(vertical: AppSpace.x3),
                                child: Center(
                                  child: SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  ),
                                ),
                              )
                            : _historyError != null
                                ? Text(
                                    _historyError!,
                                    style: const TextStyle(
                                      color: AppColors.danger,
                                      fontSize: 13,
                                    ),
                                  )
                                : _history.isEmpty
                                    ? const InlineEmpty(
                                        'Belum ada penyesuaian stok.',
                                      )
                                    : Column(
                                        children: [
                                          for (var i = 0;
                                              i < _history.length;
                                              i++) ...[
                                            if (i > 0)
                                              const Divider(
                                                  height: AppSpace.x6),
                                            _AdjustmentRow(item: _history[i]),
                                          ],
                                        ],
                                      ),
                      ),
                      AppPadding.sectionGap,

                      ElevatedButton.icon(
                        onPressed: () =>
                            context.go('/owner/products/${p.id}/edit'),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Edit produk'),
                      ),
                      const SizedBox(height: AppSpace.x2),
                      TextButton(
                        onPressed: () => _confirmDeactivate(p),
                        child: const Text(
                          'Nonaktifkan produk',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _AdjustmentRow extends StatelessWidget {
  const _AdjustmentRow({required this.item});

  final StockAdjustment item;

  @override
  Widget build(BuildContext context) {
    final added = item.changeQty > 0;
    return Row(
      children: [
        IconBadge(
          icon: added ? Icons.add_rounded : Icons.remove_rounded,
          size: 36,
          radius: 11,
          color: added ? AppColors.success : AppColors.danger,
          background: added ? AppColors.successSoft : AppColors.dangerSoft,
        ),
        const SizedBox(width: AppSpace.x3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.reasonLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.note?.isNotEmpty == true
                    ? '${formatTanggal(item.createdAt)} • ${item.note}'
                    : formatTanggal(item.createdAt),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Text(
          '${added ? '+' : ''}${item.changeQty}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: added ? AppColors.success : AppColors.danger,
          ),
        ),
      ],
    );
  }
}
