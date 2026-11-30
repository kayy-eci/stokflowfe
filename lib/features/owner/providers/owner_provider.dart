import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/models/category_model.dart';
import '../data/models/product_model.dart';
import '../data/models/stock_adjustment_model.dart';
import '../data/owner_service.dart';

String _msg(Object e) => e is ApiException ? e.message : 'Tidak dapat menyambung ke server. Coba lagi.';

class OwnerNotifier extends ChangeNotifier {
  OwnerNotifier(this.service);
  final OwnerService service;

  bool loading = false;
  String? error;
  bool get hasError => error != null;

  List<ProductModel> products = [];
  List<CategoryModel> categories = [];

  String query = '';
  int? categoryFilter; // null = semua kategori

  List<ProductModel> get filteredProducts => products.where((p) {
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

  /// Simpan produk; mengembalikan produk hasil server (null kalau gagal).
  /// Pemanggil butuh id-nya untuk mengunggah foto setelah produk baru dibuat.
  Future<ProductModel?> saveProduct(ProductModel p, {int? editId}) async {
    try {
      final saved = editId == null ? await service.createProduct(p) : await service.updateProduct(editId, p);
      final i = products.indexWhere((e) => e.id == saved.id);
      if (i >= 0) { products[i] = saved; } else { products = [...products, saved]; }
      notifyListeners();
      return saved;
    } catch (e) { error = _msg(e); notifyListeners(); return null; }
  }

  /// Unggah/ganti foto produk lalu selaraskan baris di list.
  Future<bool> uploadImage(
    int productId, {
    required List<int> bytes,
    required String filename,
    String? contentType,
  }) async {
    try {
      final saved = await service.uploadProductImage(
        productId,
        bytes: bytes,
        filename: filename,
        contentType: contentType,
      );
      products = [for (final p in products) p.id == saved.id ? saved : p];
      notifyListeners();
      return true;
    } catch (e) { error = _msg(e); notifyListeners(); return false; }
  }

  /// Hapus foto produk (tetap dipertahankan sebagai produk tanpa gambar).
  Future<bool> removeImage(int productId) async {
    try {
      final saved = await service.deleteProductImage(productId);
      products = [for (final p in products) p.id == saved.id ? saved : p];
      notifyListeners();
      return true;
    } catch (e) { error = _msg(e); notifyListeners(); return false; }
  }

  Future<bool> deactivate(int id) async {
    try {
      await service.deactivateProduct(id);
      products = products.where((e) => e.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) { error = _msg(e); notifyListeners(); return false; }
  }

  Future<bool> saveCategory(int? id, String name) async {
    try {
      final saved = id == null ? await service.createCategory(name) : await service.updateCategory(id, name);
      final i = categories.indexWhere((e) => e.id == saved.id);
      if (i >= 0) { categories[i] = saved; } else { categories = [...categories, saved]; }
      notifyListeners();
      return true;
    } catch (e) { error = _msg(e); notifyListeners(); return false; }
  }

  /// Tambah/kurangi stok lalu selaraskan produk di list tanpa fetch ulang.
  /// [changeQty] positif = restock, negatif = koreksi/susut/retur.
  Future<bool> adjustStock({
    required int productId,
    required int changeQty,
    required String reason,
    String? note,
  }) async {
    try {
      await service.createAdjustment(
        productId: productId,
        changeQty: changeQty,
        reason: reason,
        note: note,
      );
      products = products.map((p) {
        if (p.id != productId) return p;
        return ProductModel(
          id: p.id,
          sku: p.sku,
          name: p.name,
          categoryId: p.categoryId,
          costPrice: p.costPrice,
          sellPrice: p.sellPrice,
          stockQty: p.stockQty + changeQty,
          lowStockThreshold: p.lowStockThreshold,
          isActive: p.isActive,
          imageUrl: p.imageUrl,
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
        );
      }).toList();
      notifyListeners();
      return true;
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return false;
    }
  }

  /// Riwayat adjustment satu produk (dipanggil dari layar detail).
  Future<List<StockAdjustment>> loadAdjustments(int productId) =>
      service.getAdjustments(productId);

  Future<bool> deleteCategory(int id) async {
    try {
      await service.deleteCategory(id);
      categories = categories.where((e) => e.id != id).toList();
      // Produk ikut jadi tanpa kategori, selaraskan tampilan lokal.
      products = products.map((p) => p.categoryId == id
          ? ProductModel(id: p.id, sku: p.sku, name: p.name, categoryId: null, costPrice: p.costPrice, sellPrice: p.sellPrice, stockQty: p.stockQty, lowStockThreshold: p.lowStockThreshold, isActive: p.isActive, imageUrl: p.imageUrl, createdAt: p.createdAt, updatedAt: p.updatedAt)
          : p).toList();
      notifyListeners();
      return true;
    } catch (e) { error = _msg(e); notifyListeners(); return false; }
  }
}

final ownerServiceProvider = Provider<OwnerService>((ref) => OwnerService(ref.read(apiClientProvider)));

final ownerProvider = ChangeNotifierProvider<OwnerNotifier>((ref) => OwnerNotifier(ref.read(ownerServiceProvider)));
