import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/json.dart';
import '../../auth/providers/auth_provider.dart';
import '../../owner/data/models/category_model.dart';
import '../../owner/data/models/product_model.dart';
import '../data/order_model.dart';
import '../data/payment_method.dart';
import '../data/staff_service.dart';

String _msg(Object e) => e is ApiException ? e.message : 'Tidak dapat menyambung ke server. Coba lagi.';

/// Satu baris keranjang: produk + jumlah yang dipilih staff.
class CartItem {
  CartItem({required this.product, required this.quantity});
  final ProductModel product;
  final int quantity;
  num get subtotal => product.sellPrice * quantity;
}

/// Keranjang lokal (belum ke server). Total dihitung otomatis di sini.
class CartNotifier extends ChangeNotifier {
  final List<CartItem> items = [];

  int get count => items.fold(0, (s, e) => s + e.quantity);
  num get total => items.fold<num>(0, (s, e) => s + e.subtotal);
  bool get isEmpty => items.isEmpty;

  int qtyOf(int productId) {
    for (final e in items) {
      if (e.product.id == productId) return e.quantity;
    }
    return 0;
  }

  /// Tambah 1. Dibatasi stok produk (tidak boleh melebihi stok).
  void add(ProductModel product) {
    final i = items.indexWhere((e) => e.product.id == product.id);
    if (i >= 0) {
      if (items[i].quantity < product.stockQty) {
        items[i] = CartItem(product: product, quantity: items[i].quantity + 1);
      }
    } else if (product.stockQty > 0) {
      items.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void setQty(ProductModel product, int qty) {
    final i = items.indexWhere((e) => e.product.id == product.id);
    if (i < 0) return;
    if (qty <= 0) {
      items.removeAt(i);
    } else {
      items[i] = CartItem(product: product, quantity: qty.clamp(1, product.stockQty));
    }
    notifyListeners();
  }

  void remove(int productId) {
    items.removeWhere((e) => e.product.id == productId);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

/// Katalog produk staff: fetch + search + filter kategori.
class CatalogNotifier extends ChangeNotifier {
  CatalogNotifier(this.service);
  final StaffService service;

  bool loading = false;
  String? error;
  bool get hasError => error != null;

  List<ProductModel> products = [];
  List<CategoryModel> categories = [];
  String query = '';
  int? categoryFilter;

  List<ProductModel> get filtered => products.where((p) {
        if (categoryFilter != null && p.categoryId != categoryFilter) return false;
        final q = query.trim().toLowerCase();
        if (q.isEmpty) return true;
        return p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q);
      }).toList();

  String? categoryName(int? id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return null;
  }

  void setQuery(String v) { query = v; notifyListeners(); }
  void setCategoryFilter(int? id) { categoryFilter = id; notifyListeners(); }

  Future<void> fetch() async {
    loading = true; error = null; notifyListeners();
    try {
      final results = await Future.wait([service.getProducts(), service.getCategories()]);
      products = results[0] as List<ProductModel>;
      categories = results[1] as List<CategoryModel>;
    } catch (e) {
      error = _msg(e);
    }
    loading = false; notifyListeners();
  }
}

/// Riwayat transaksi staff + checkout (POST /staff/orders).
class StaffOrdersNotifier extends ChangeNotifier {
  StaffOrdersNotifier(this.service);
  final StaffService service;

  bool loading = false;
  String? error;
  bool get hasError => error != null;
  List<StaffOrder> orders = [];

  Future<void> fetch() async {
    loading = true; error = null; notifyListeners();
    try {
      orders = await service.getOrders();
    } catch (e) {
      error = _msg(e);
    }
    loading = false; notifyListeners();
  }

  /// Checkout dari snapshot keranjang. Mengembalikan [CreatedOrder] untuk
  /// struk, atau null kalau gagal (error diisi pesan backend, mis. stok kurang
  /// atau uang tunai kurang dari total).
  ///
  /// Metode bayar dan uang diterima ikut disimpan backend di tabel `orders`.
  Future<CreatedOrder?> checkout(
    List<CartItem> cart, {
    required PaymentMethod method,
    num? cashReceived,
  }) async {
    if (cart.isEmpty) {
      error = 'Keranjang kosong';
      notifyListeners();
      return null;
    }
    try {
      final body = await service.createOrder(
        [
          for (final e in cart) (productId: e.product.id, quantity: e.quantity),
        ],
        paymentMethod: method.value,
        cashReceived: cashReceived,
      );
      final data = body['data'];
      if (data is! Map<String, dynamic>) {
        error = 'Respons backend tidak valid';
        notifyListeners();
        return null;
      }
      // Nama produk diambil dari snapshot keranjang, karena response
      // backend hanya berisi product_id / unit_price / subtotal.
      final names = {for (final e in cart) e.product.id: e.product.name};
      final rawItems = data['items'] is List ? data['items'] as List : [];
      // Semua angka lewat asInt/asNum: backend mengirim `id` sebagai string
      // dan `numeric` (total, harga) sebagai string juga.
      return CreatedOrder(
        id: asInt(data['id']),
        totalAmount: asNum(data['total_amount'], cart.fold<num>(0, (s, e) => s + e.subtotal)),
        createdAt: asDateTime(data['created_at']) ?? DateTime.now(),
        items: [
          for (final raw in rawItems)
            if (raw is Map)
              CreatedOrderItem(
                productId: asInt(raw['productId']),
                name: names[asInt(raw['productId'])] ?? '-',
                quantity: asInt(raw['quantity']),
                unitPrice: asNum(raw['unitPrice']),
                subtotal: asNum(raw['subtotal']),
              ),
        ],
        paymentMethod: method,
        cashReceived: cashReceived,
      );
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return null;
    }
  }

  /// Detail satu order lengkap dengan item — dipakai layar Detail Transaksi.
  Future<StaffOrder?> fetchDetail(int id) async {
    try {
      return await service.getOrderDetail(id);
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return null;
    }
  }
}

final staffServiceProvider = Provider<StaffService>((ref) => StaffService(ref.read(apiClientProvider)));
final cartProvider = ChangeNotifierProvider<CartNotifier>((ref) => CartNotifier());
final catalogProvider = ChangeNotifierProvider<CatalogNotifier>((ref) => CatalogNotifier(ref.read(staffServiceProvider)));
final staffOrdersProvider = ChangeNotifierProvider<StaffOrdersNotifier>((ref) => StaffOrdersNotifier(ref.read(staffServiceProvider)));
