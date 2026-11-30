import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../../providers/staff_provider.dart';
import 'checkout_sheet.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang kosong')),
      );
      return;
    }
    final request = await showCheckoutSheet(context);
    if (request == null) return;
    if (!context.mounted) return;

    final snapshot = List.of(cart.items);
    // Keranjang baru dikosongkan setelah order sukses — kalau checkout gagal,
    // isinya tetap utuh supaya staff bisa langsung mencoba lagi.
    final order = await ref.read(staffOrdersProvider.notifier).checkout(
          snapshot,
          method: request.method,
          cashReceived: request.cashReceived,
        );
    if (!context.mounted) return;
    if (order != null) {
      ref.read(cartProvider.notifier).clear();
      context.go('/staff/receipt', extra: order);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(staffOrdersProvider).error ?? 'Checkout gagal',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);

    final body = cart.isEmpty
        ? _EmptyCart(onBrowse: () => context.go('/staff/catalog'))
        : ListView.builder(
              padding: AppPadding.page,
              itemCount: cart.items.length,
              itemBuilder: (_, i) {
                final e = cart.items[i];
                return LedgerRow(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.x4,
                    vertical: AppSpace.x3,
                  ),
                  child: Column(
                      children: [
                        Row(
                          children: [
                            ProductThumb(
                              label: e.product.name,
                              seed: e.product.sku,
                              imageUrl: e.product.imageUrl,
                              size: 46,
                            ),
                            const SizedBox(width: AppSpace.x3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    e.product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatRupiah(e.product.sellPrice),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus dari keranjang',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: AppColors.danger,
                              ),
                              onPressed: () => notifier.remove(e.product.id),
                            ),
                          ],
                        ),
                        const Divider(height: AppSpace.x4),
                        Row(
                          children: [
                            QtyStepper(
                              value: e.quantity,
                              onDecrement: () => notifier.setQty(
                                e.product,
                                e.quantity - 1,
                              ),
                              onIncrement: e.quantity >= e.product.stockQty
                                  ? null
                                  : () => notifier.add(e.product),
                            ),
                            const Spacer(),
                            Text(
                              formatRupiah(e.subtotal),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                );
              },
            );

    return AppScreen(
      title: 'Keranjang',
      backTo: '/staff/catalog',
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.x4,
                  AppSpace.x3,
                  AppSpace.x4,
                  AppSpace.x4,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${cart.count} item',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          formatRupiah(cart.total),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.x3),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _confirm(context, ref),
                        child: const Text('Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      child: body,
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.x6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 72,
              width: 72,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 30,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpace.x4),
            Text(
              'Keranjang masih kosong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpace.x1),
            Text(
              'Pilih produk dari katalog untuk mulai transaksi.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpace.x6),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: onBrowse,
                child: const Text('Buka katalog'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
