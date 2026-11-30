import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/form_bits.dart';
import '../../data/models/product_model.dart';
import '../../data/models/stock_adjustment_model.dart';
import '../../providers/owner_provider.dart';

/// Bottom sheet penyesuaian stok. Mengembalikan `true` kalau berhasil
/// disimpan, `null`/`false` kalau dibatalkan.
Future<bool?> showStockAdjustmentSheet(BuildContext context, ProductModel p) {
  return showAppSheet<bool>(
    context: context,
    title: 'Sesuaikan stok',
    subtitle: p.name,
    builder: (_) => _StockAdjustmentSheet(product: p),
  );
}

class _StockAdjustmentSheet extends ConsumerStatefulWidget {
  const _StockAdjustmentSheet({required this.product});

  final ProductModel product;

  @override
  ConsumerState<_StockAdjustmentSheet> createState() =>
      _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends ConsumerState<_StockAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _qty = TextEditingController();
  final _note = TextEditingController();
  String _reason = stockReasons.first.$1;
  bool _saving = false;

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Positif untuk restock/retur, negatif untuk koreksi/susut kecuali
  /// pengguna mengetik tanda minus sendiri. Cukup isi magnitude.
  int _signedQty() {
    final raw = int.tryParse(_qty.text.trim()) ?? 0;
    final subtract = _reason == 'shrinkage' || _reason == 'correction';
    return subtract ? -raw.abs() : raw.abs();
  }

  int get _preview => widget.product.stockQty + _signedQty();

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final qty = _signedQty();
    if (qty == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah penyesuaian tidak boleh 0')),
      );
      return;
    }
    if (_preview < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok akhir tidak boleh negatif')),
      );
      return;
    }

    setState(() => _saving = true);
    final ok = await ref.read(ownerProvider.notifier).adjustStock(
          productId: widget.product.id,
          changeQty: qty,
          reason: _reason,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(ownerProvider).error ?? 'Gagal menyesuaikan'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final qty = _signedQty();
    final preview = _preview;
    final subtract = _reason == 'shrinkage' || _reason == 'correction';

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FieldLabel('Jenis penyesuaian'),
          Wrap(
            spacing: AppSpace.x2,
            runSpacing: AppSpace.x2,
            children: [
              for (final r in stockReasons)
                ChoiceChip(
                  label: Text(r.$2),
                  selected: _reason == r.$1,
                  onSelected: (_) => setState(() => _reason = r.$1),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.x4),

          const FieldLabel('Jumlah'),
          TextFormField(
            controller: _qty,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: '0',
              prefixText: subtract ? '− ' : '+ ',
            ),
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              if (n == null) return 'Harus angka bulat';
              if (n == 0) return 'Tidak boleh 0';
              return null;
            },
          ),
          const SizedBox(height: AppSpace.x4),

          const FieldLabel('Catatan (opsional)'),
          TextFormField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Mis. stok masuk dari pemasok',
            ),
          ),
          const SizedBox(height: AppSpace.x4),

          AppCard(
            color: AppColors.field,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x3,
              vertical: AppSpace.x3,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Preview(
                    label: 'Sekarang',
                    value: '${widget.product.stockQty}',
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.inkFaint,
                ),
                Expanded(
                  child: _Preview(
                    label: 'Setelah',
                    value: '$preview',
                    danger: preview < 0,
                  ),
                ),
                Expanded(
                  child: _Preview(
                    label: 'Perubahan',
                    value: '${qty > 0 ? '+' : ''}$qty',
                    accent: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.x6),

          ElevatedButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const ButtonSpinner()
                : const Text('Simpan penyesuaian'),
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.label,
    required this.value,
    this.danger = false,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool danger;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? AppColors.danger
        : accent
            ? AppColors.primary
            : AppColors.ink;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: AppColors.inkSoft),
        ),
      ],
    );
  }
}
