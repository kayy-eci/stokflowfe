import '../../../../core/utils/json.dart';

/// Model produk dari backend (`GET /owner/products`) dan katalog staff
/// (`GET /staff/products`). Field mengikuti `ProductResponseSchema`.
class ProductModel {
  ProductModel({
    required this.id,
    required this.sku,
    required this.name,
    this.categoryId,
    required this.costPrice,
    required this.sellPrice,
    required this.stockQty,
    required this.lowStockThreshold,
    required this.isActive,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String sku;
  final String name;
  final int? categoryId;
  final num costPrice;
  final num sellPrice;
  final int stockQty;
  final int lowStockThreshold;
  final bool isActive;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Stok menipis kalau stok <= threshold (sama seperti query backend
  /// `GET /owner/reports/low-stock`).
  bool get isLowStock => stockQty <= lowStockThreshold;

  bool get isOutOfStock => stockQty <= 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: asInt(json['id']),
      sku: json['sku']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      categoryId: json['category_id'] == null ? null : asInt(json['category_id']),
      costPrice: asNum(json['cost_price']),
      sellPrice: asNum(json['sell_price']),
      stockQty: asInt(json['stock_qty']),
      lowStockThreshold: asInt(json['low_stock_threshold'], 5),
      isActive: json['is_active'] == true,
      imageUrl: json['image_url']?.toString(),
      createdAt: asDateTime(json['created_at']),
      updatedAt: asDateTime(json['updated_at']),
    );
  }

  /// Body untuk POST /owner/products. `categoryId: null` dikirim eksplisit
  /// supaya produk bisa tanpa kategori; zod menerima nullable.
  Map<String, dynamic> toCreateJson() => {
        'sku': sku,
        'name': name,
        'category_id': categoryId,
        'cost_price': costPrice.toDouble(),
        'sell_price': sellPrice.toDouble(),
        'stock_qty': stockQty,
        'low_stock_threshold': lowStockThreshold,
        'is_active': isActive,
        'image_url': imageUrl,
      };

  /// Body untuk PUT /owner/products/:id — semua field opsional di backend.
  Map<String, dynamic> toUpdateJson() => {
        'sku': sku,
        'name': name,
        'category_id': categoryId,
        'cost_price': costPrice.toDouble(),
        'sell_price': sellPrice.toDouble(),
        'stock_qty': stockQty,
        'low_stock_threshold': lowStockThreshold,
        'image_url': imageUrl,
      };
}
