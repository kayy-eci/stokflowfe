import '../../../../core/utils/json.dart';
import '../../../staff/data/payment_method.dart';

/// Satu item transaksi dari `GET /owner/orders/:id`.
class OwnerOrderItem {
  OwnerOrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  final String name;
  final int quantity;
  final num unitPrice;
  final num subtotal;

  factory OwnerOrderItem.fromJson(Map<String, dynamic> json) => OwnerOrderItem(
        name: json['product_name']?.toString() ?? '-',
        quantity: asInt(json['quantity']),
        unitPrice: asNum(json['unit_price']),
        subtotal: asNum(json['subtotal']),
      );
}

/// Detail lengkap satu transaksi (semua staff) untuk layar owner.
class OwnerOrderDetail {
  OwnerOrderDetail({
    required this.id,
    required this.staffName,
    required this.totalAmount,
    required this.createdAt,
    required this.paymentMethod,
    this.cashReceived,
    required this.items,
  });

  final int id;
  final String staffName;
  final num totalAmount;
  final DateTime? createdAt;
  final PaymentMethod paymentMethod;
  final num? cashReceived;
  final List<OwnerOrderItem> items;

  num? get change =>
      cashReceived == null ? null : cashReceived! - totalAmount;

  factory OwnerOrderDetail.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] is List ? json['items'] as List : const [];
    return OwnerOrderDetail(
      id: asInt(json['id']),
      staffName: json['staff_name']?.toString() ?? '-',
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
            OwnerOrderItem.fromJson(Map<String, dynamic>.from(raw)),
      ],
    );
  }
}
