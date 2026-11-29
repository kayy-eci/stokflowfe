import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/form_bits.dart';
import '../../data/payment_method.dart';
import '../../providers/staff_provider.dart';

/// Hasil checkout dari sheet: metode + uang tunai (kalau ada).
typedef CheckoutRequest = ({PaymentMethod method, num? cashReceived});

/// Sheet checkout: ringkasan item, metode bayar, uang diterima & kembalian
/// untuk tunai. Mengembalikan [CheckoutRequest] atau null kalau batal.
Future<CheckoutRequest?> showCheckoutSheet(BuildContext context) {
  return showAppSheet<CheckoutRequest>(
    context: context,
    title: 'Checkout',
    subtitle: 'Konfirmasi metode pembayaran',
    builder: (_) => const _CheckoutSheet(),
  );
}

class _CheckoutSheet extends ConsumerStatefulWidget {
  const _CheckoutSheet();

  @override
  ConsumerState<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<_CheckoutSheet> {
  final _cash = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  num get _total => ref.watch(cartProvider).total;

  num get _received {
    // Terima format "25.000" maupun "25000"; koma dipakai sebagai desimal.
    final raw = _cash.text.trim().replaceAll('.', '').replaceAll(',', '.');
    return num.tryParse(raw) ?? 0;
  }

  num? get _change => _method.needsCash ? _received - _total : null;

  bool get _canSubmit =>
      !_method.needsCash || (_received >= _total && _received > 0);

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final changeNegative = (_change ?? 0) < 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ringkasan item.
        AppCard(
          padding: const EdgeInsets.all(AppSpace.x3),
          child: Column(
            children: [
              for (var i = 0; i < cart.items.length; i++) ...[
                if (i > 0) const Divider(height: AppSpace.x4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${cart.items[i].product.name} × ${cart.items[i].quantity}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.x2),
                    Text(
                      formatRupiah(cart.items[i].subtotal),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ],
              const Divider(height: AppSpace.x6),
              // Satu kemunculan Kuning Label di layar ini: sorotan total.
              // Teks memakai Tinta Teks di atas kuning (bukan kuning di putih).
              Container(
                color: AppColors.accent,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.x3,
                  vertical: AppSpace.x3,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total tagihan',
                        style: TextStyle(
                          fontFamily: AppType.family,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      formatRupiah(cart.total),
                      style: const TextStyle(
                        fontFamily: AppType.family,
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.x4),

        const FieldLabel('Metode bayar'),
        Wrap(
          spacing: AppSpace.x2,
          children: [
            for (final m in PaymentMethod.values)
              ChoiceChip(
                label: Text(m.label),
                selected: _method == m,
                onSelected: (_) => setState(() => _method = m),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.x4),

        if (_method.needsCash) ...[
          const FieldLabel('Uang diterima'),
          TextField(
            controller: _cash,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: '0',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: AppSpace.x3),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x4,
              vertical: AppSpace.x3,
            ),
            decoration: BoxDecoration(
              color:
                  changeNegative ? AppColors.dangerSoft : AppColors.successSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    changeNegative ? 'Kurang' : 'Kembalian',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: changeNegative
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                  ),
                ),
                Text(
                  formatRupiah((_change ?? 0).abs()),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color:
                        changeNegative ? AppColors.danger : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.x4),
        ],

        const SizedBox(height: AppSpace.x1),
        ElevatedButton(
          onPressed: _canSubmit
              ? () => Navigator.pop(
                    context,
                    (
                      method: _method,
                      cashReceived: _method.needsCash ? _received : null,
                    ),
                  )
              : null,
          child: const Text('Konfirmasi pembayaran'),
        ),
      ],
    );
  }
}
