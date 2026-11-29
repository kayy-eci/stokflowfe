import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../owner/data/models/product_model.dart';

/// Bottom sheet "Pilih jumlah" sebelum produk masuk keranjang.
/// Mengembalikan jumlah yang dipilih, atau null kalau batal.
Future<int?> showQuantitySheet(
  BuildContext context,
  ProductModel product,
  int inCart,
) {
  return showAppSheet<int>(
    context: context,
    title: product.name,
    subtitle: 'Stok tersedia ${product.stockQty}',
    builder: (_) => _QuantitySheet(product: product, inCart: inCart),
  );
}

class _QuantitySheet extends StatefulWidget {
  const _QuantitySheet({required this.product, required this.inCart});

  final ProductModel product;
  final int inCart;

  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late int _qty = widget.inCart > 0 ? widget.inCart : 1;

  /// Batas atas tetap stok produk — keranjang tidak boleh melebihi stok yang
  /// terlihat, supaya checkout tidak langsung ditolak backend.
  int get _max => widget.product.stockQty;

  void _set(int v) {
    setState(() => _qty = v.clamp(1, _max < 1 ? 1 : _max));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProductThumb(
              label: p.name,
              seed: p.sku,
              imageUrl: p.imageUrl,
              size: 56,
            ),
            const SizedBox(width: AppSpace.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatRupiah(p.sellPrice),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  if (p.isLowStock) ...[
                    const SizedBox(height: AppSpace.x1),
                    const StatusChip('Menipis', tone: ChipTone.warn),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.x4),

        AppCard(
          color: AppColors.field,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.x4,
            vertical: AppSpace.x3,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Jumlah',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
              QtyStepper(
                value: _qty,
                height: 42,
                onDecrement: _qty > 1 ? () => _set(_qty - 1) : null,
                onIncrement: _qty < _max ? () => _set(_qty + 1) : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.x3),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.x4,
            vertical: AppSpace.x3,
          ),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
              Text(
                formatRupiah(p.sellPrice * _qty),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.x6),

        FilledButton.icon(
          onPressed: _max < 1 ? null : () => Navigator.pop(context, _qty),
          icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
          label: Text(
            widget.inCart > 0 ? 'Ubah di keranjang' : 'Tambah ke keranjang',
          ),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
        ),
      ],
    );
  }
}
