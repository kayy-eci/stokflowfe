import '../../../../core/utils/json.dart';
import 'payment_method.dart';

/// Item order yang dibuat (dari response POST /staff/orders).
class CreatedOrderItem {
  CreatedOrderItem({required this.productId, required this.name, required this.quantity, required this.unitPrice, required this.subtotal});
  final int productId;
  final String name;
  final int quantity;
  final num unitPrice;
  final num subtotal;
}

/// Order yang baru dibuat — dipakai untuk layar struk.
///
/// `paymentMethod` dan `cashReceived` kini tersimpan di tabel `orders`,
/// jadi struk menampilkan nilai dari server, bukan label sementara.
class CreatedOrder {
  CreatedOrder({
    required this.id,
    required this.totalAmount,
    required this.createdAt,
    required this.items,
    this.paymentMethod = PaymentMethod.cash,
    this.cashReceived,
  });
  final int id;
  final num totalAmount;
  final DateTime? createdAt;
  final List<CreatedOrderItem> items;
  final PaymentMethod paymentMethod;
  final num? cashReceived;

  String get paymentLabel => paymentMethod.label;

  /// Kembalian hanya bermakna untuk tunai dengan uang diterima terisi.
  num? get change => cashReceived == null ? null : cashReceived! - totalAmount;
}

/// Satu order dari `GET /staff/orders`, atau detail lengkap dari
/// `GET /staff/orders/:id` (yang ikut mengirim `items`).
class StaffOrder {
  StaffOrder({
    required this.id,
    required this.staffId,
    required this.totalAmount,
    required this.createdAt,
    this.paymentMethod = PaymentMethod.cash,
    this.cashReceived,
    this.items = const [],
  });
  final int id;
  final int staffId;
  final num totalAmount;
  final DateTime? createdAt;
  final PaymentMethod paymentMethod;
  final num? cashReceived;
  final List<StaffOrderItem> items;

  num? get change => cashReceived == null ? null : cashReceived! - totalAmount;

  factory StaffOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] is List ? json['items'] as List : const [];
    return StaffOrder(
      id: asInt(json['id']),
      staffId: asInt(json['staff_id']),
      totalAmount: asNum(json['total_amount']),
      createdAt: asDateTime(json['created_at']),
      paymentMethod: PaymentMethod.fromValue(
        json['payment_method']?.toString(),
      ),
      cashReceived:
          json['cash_received'] == null ? null : asNum(json['cash_received']),
      items: [
        for (final raw in rawItems)
          if (raw is Map)
            StaffOrderItem(
              name: raw['product_name']?.toString() ??
                  raw['name']?.toString() ??
                  '-',
              quantity: asInt(raw['quantity']),
              unitPrice: asNum(raw['unit_price']),
              subtotal: asNum(raw['subtotal']),
            ),
      ],
    );
  }
}

/// Item di dalam satu order. Nama diambil dari snapshot `product_name`
/// yang disimpan backend saat transaksi dibuat.
class StaffOrderItem {
  StaffOrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });
  final String name;
  final int quantity;
  final num unitPrice;
  final num subtotal;
}
