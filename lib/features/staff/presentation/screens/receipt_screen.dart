import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_padding.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../data/order_model.dart';

/// Struk — satu-satunya layar ekspresif di aplikasi.
///
/// Meniru kertas printer thermal: monospace, garis putus-putus, dan tepi
/// bawah bergerigi. Di luar layar ini monospace tidak dipakai.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.order});

  final CreatedOrder order;

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Struk',
      backTo: '/staff/catalog',
      child: SingleChildScrollView(
        padding: AppPadding.pageWide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.check_circle_outline_rounded,
                size: 28, color: AppColors.success),
            const SizedBox(height: AppSpace.x2),
            Text('Transaksi dicatat', style: AppType.headingSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.x1),
            Text(formatTanggal(order.createdAt),
                style: AppType.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.x6),

            // Kertas struk dengan tepi bergerigi di bawah.
            CustomPaint(
              foregroundPainter: _ReceiptEdgePainter(color: AppColors.surface),
              child: Container(
                color: AppColors.card,
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.x4, AppSpace.x4, AppSpace.x4, AppSpace.x6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('STOKFLOW', style: _thermal(bold: true), textAlign: TextAlign.center),
                    const SizedBox(height: AppSpace.x1),
                    Text('Kasir & stok UMKM', style: _thermal(), textAlign: TextAlign.center),
                    const SizedBox(height: AppSpace.x3),
                    const _Dashed(),
                    const SizedBox(height: AppSpace.x3),
                    _thermalRow('No. order', '#${order.id}'),
                    _thermalRow('Waktu', formatTanggal(order.createdAt)),
                    _thermalRow('Metode', order.paymentLabel),
                    const SizedBox(height: AppSpace.x2),
                    const _Dashed(),
                    const SizedBox(height: AppSpace.x3),
                    for (final e in order.items) ...[
                      _thermalRow(e.name, formatRupiah(e.subtotal)),
                      const SizedBox(height: AppSpace.x1),
                      _thermalRow('  ${e.quantity} x ${formatRupiah(e.unitPrice)}', ''),
                      const SizedBox(height: AppSpace.x2),
                    ],
                    const _Dashed(),
                    const SizedBox(height: AppSpace.x3),
                    // Sorotan total — satu kemunculan Kuning Label di layar ini.
                    Container(
                      color: AppColors.accent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.x3, vertical: AppSpace.x3,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('TOTAL',
                                style: _thermal(bold: true, color: AppColors.ink)),
                          ),
                          Text(formatRupiah(order.totalAmount),
                              style: _thermal(bold: true, color: AppColors.ink)),
                        ],
                      ),
                    ),
                    if (order.cashReceived != null) ...[
                      const SizedBox(height: AppSpace.x3),
                      _thermalRow('Uang diterima', formatRupiah(order.cashReceived!)),
                      const SizedBox(height: AppSpace.x1),
                      _thermalRow('Kembalian', formatRupiah(order.change ?? 0)),
                    ],
                    const SizedBox(height: AppSpace.x3),
                    const _Dashed(),
                    const SizedBox(height: AppSpace.x3),
                    Text('Terima kasih', style: _thermal(), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            AppPadding.sectionGap,

            FilledButton(
              onPressed: () => context.go('/staff/catalog'),
              child: const Text('Transaksi baru'),
            ),
            const SizedBox(height: AppSpace.x2),
            OutlinedButton(
              onPressed: () => context.go('/staff/orders'),
              child: const Text('Lihat riwayat'),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _thermal({bool bold = false, Color color = AppColors.ink}) => TextStyle(
        fontFamily: AppType.mono,
        fontSize: 13,
        height: 1.5,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  Widget _thermalRow(String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: _thermal())),
          const SizedBox(width: AppSpace.x2),
          Text(value, style: _thermal()),
        ],
      );
}

class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 1,
        child: DashedLine(color: AppColors.line),
      );
}

/// Garis putus-putus seperti pemisah pada kuitansi thermal.
class DashedLine extends LeafRenderObjectWidget {
  const DashedLine({super.key, required this.color});

  final Color color;

  @override
  RenderObject createRenderObject(BuildContext context) => DashedRender(color);

  @override
  void updateRenderObject(BuildContext context, covariant DashedRender renderObject) {
    renderObject.color = color;
  }
}

class DashedRender extends RenderBox {
  DashedRender(this._color);

  Color _color;
  Color get color => _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    size = constraints.constrain(Size(constraints.maxWidth, 1));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    const dash = 4.0;
    final paint = Paint()..color = _color..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(
        offset + Offset(x, 0.5),
        offset + Offset((x + dash).clamp(0, size.width), 0.5),
        paint,
      );
    }
  }
}

/// Menggambar gerigi di tepi bawah kertas: latar halaman memotong kertas
/// membentuk segitiga seperti bekas robek struk.
class _ReceiptEdgePainter extends CustomPainter {
  const _ReceiptEdgePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const teeth = 18.0;
    final width = size.width / teeth;
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path();
    for (var i = 0; i < teeth.toInt(); i++) {
      final left = i * width;
      path.moveTo(left, size.height - 10);
      path.lineTo(left + width / 2, size.height);
      path.lineTo(left + width, size.height - 10);
      path.close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ReceiptEdgePainter old) => old.color != color;
}
