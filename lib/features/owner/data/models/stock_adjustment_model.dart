import '../../../../core/utils/json.dart';

/// Satu catatan penyesuaian stok dari backend
/// (`POST /owner/stock-adjustments`, `GET /owner/products/:id/adjustments`).
class StockAdjustment {
  StockAdjustment({
    required this.id,
    required this.productId,
    required this.adjustedBy,
    required this.changeQty,
    required this.reason,
    this.note,
    this.createdAt,
  });

  final int id;
  final int productId;
  final int adjustedBy;
  final int changeQty;

  /// Salah satu: restock, correction, shrinkage, return.
  final String reason;
  final String? note;
  final DateTime? createdAt;

  String get reasonLabel => switch (reason) {
        'restock' => 'Restock',
        'correction' => 'Koreksi',
        'shrinkage' => 'Susut',
        'return' => 'Retur',
        _ => reason,
      };

  factory StockAdjustment.fromJson(Map<String, dynamic> json) {
    return StockAdjustment(
      id: asInt(json['id']),
      productId: asInt(json['product_id']),
      adjustedBy: asInt(json['adjusted_by']),
      changeQty: asInt(json['change_qty']),
      reason: json['reason']?.toString() ?? 'correction',
      note: json['note']?.toString(),
      createdAt: asDateTime(json['created_at']),
    );
  }
}

/// Label + nilai `reason` yang diterima backend.
const stockReasons = <(String value, String label)>[
  ('restock', 'Restock'),
  ('correction', 'Koreksi'),
  ('shrinkage', 'Susut'),
  ('return', 'Retur'),
];
