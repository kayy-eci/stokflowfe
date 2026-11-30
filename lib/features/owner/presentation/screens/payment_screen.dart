import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/form_bits.dart';
import '../../data/models/subscription_model.dart';
import '../../providers/subscription_provider.dart';

/// Alur bayar simulasi: pilih metode → tampil instruksi → "Bayar" →
/// konfirmasi ke backend. Tidak ada gateway asli; tombol Bayar memanggil
/// endpoint confirm yang menandai lunas dan mengaktifkan langganan.
Future<bool?> showPaymentSheet(BuildContext context, PlanModel plan) {
  return showAppSheet<bool>(
    context: context,
    title: 'Pembayaran',
    subtitle: '${plan.name} • ${formatRupiah(plan.price)}',
    builder: (_) => _PaymentSheet(plan: plan),
  );
}

class _PaymentSheet extends ConsumerStatefulWidget {
  const _PaymentSheet({required this.plan});

  final PlanModel plan;

  @override
  ConsumerState<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<_PaymentSheet> {
  PlanPaymentMethod _method = PlanPaymentMethod.qris;
  PaymentModel? _payment;
  bool _busy = false;

  Future<void> _createInvoice() async {
    setState(() => _busy = true);
    final created = await ref
        .read(subscriptionProvider.notifier)
        .createPayment(planId: widget.plan.id, method: _method.value);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _payment = created;
    });
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(subscriptionProvider).error ?? 'Gagal membuat tagihan',
          ),
        ),
      );
    }
  }

  Future<void> _pay() async {
    final payment = _payment;
    if (payment == null) return;
    setState(() => _busy = true);
    final ok =
        await ref.read(subscriptionProvider.notifier).confirmPayment(payment.id);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(subscriptionProvider).error ?? 'Pembayaran gagal'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final payment = _payment;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (payment == null) ...[
          const FieldLabel('Metode pembayaran'),
          Wrap(
            spacing: AppSpace.x2,
            runSpacing: AppSpace.x2,
            children: [
              for (final m in PlanPaymentMethod.values)
                ChoiceChip(
                  label: Text(m.label),
                  selected: _method == m,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.x6),
          ElevatedButton(
            onPressed: _busy ? null : _createInvoice,
            child: _busy
                ? const ButtonSpinner()
                : const Text('Lanjut ke pembayaran'),
          ),
        ] else ...[
          AppCard(
            color: AppColors.field,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  payment.instructionLabel ??
                      PlanPaymentMethod.labelFor(payment.method),
                  style: AppType.bodySmall,
                ),
                const SizedBox(height: AppSpace.x2),
                SelectableText(
                  payment.instructionValue ?? payment.reference,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: AppSpace.x2),
                Text(
                  'Ref ${payment.reference}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.x4),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total tagihan',
                  style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
                ),
              ),
              Text(
                formatRupiah(payment.amount),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.x6),
          ElevatedButton(
            onPressed: _busy ? null : _pay,
            child: _busy
                ? const ButtonSpinner()
                : const Text('Bayar sekarang'),
          ),
          const SizedBox(height: AppSpace.x1),
          TextButton(
            onPressed: _busy ? null : () => setState(() => _payment = null),
            child: const Text('Ganti metode'),
          ),
        ],
        const SizedBox(height: AppSpace.x2),
        Text(
          'Pembayaran simulasi — tidak ada uang yang benar-benar ditarik.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
