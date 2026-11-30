import '../../../core/network/api_client.dart';
import 'models/category_model.dart';
import 'models/product_model.dart';
import 'models/stock_adjustment_model.dart';
List<T> _list<T>(Map<String, dynamic> body, T Function(Map<String, dynamic>) fromJson) {
  final data = body['data'];
  if (data is! List) return [];
  return data.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList();
}

T _one<T>(Map<String, dynamic> body, T Function(Map<String, dynamic>) fromJson) {
  final data = body['data'];
  if (data is! Map<String, dynamic>) throw ApiException(400, 'Respons backend tidak valid');
  return fromJson(data);
}

class OwnerService {
  OwnerService(this.apiClient);
  final ApiClient apiClient;

  Future<List<ProductModel>> getProducts() async =>
      _list(await apiClient.get('/owner/products'), ProductModel.fromJson);

  Future<ProductModel> createProduct(ProductModel product) async =>
      _one(await apiClient.post('/owner/products', body: product.toCreateJson()), ProductModel.fromJson);

  Future<ProductModel> updateProduct(int id, ProductModel product) async =>
      _one(await apiClient.put('/owner/products/$id', body: product.toUpdateJson()), ProductModel.fromJson);

  /// Backend hanya punya deactivate (soft), bukan hapus permanen.
  Future<void> deactivateProduct(int id) async {
    await apiClient.patch('/owner/products/$id/deactivate');
  }

  Future<List<CategoryModel>> getCategories() async =>
      _list(await apiClient.get('/owner/categories'), CategoryModel.fromJson);

  Future<CategoryModel> createCategory(String name) async =>
      _one(await apiClient.post('/owner/categories', body: {'name': name}), CategoryModel.fromJson);

  Future<CategoryModel> updateCategory(int id, String name) async =>
      _one(await apiClient.put('/owner/categories/$id', body: {'name': name}), CategoryModel.fromJson);

  /// Produk di kategori ini jadi tanpa kategori (diurus backend).
  Future<void> deleteCategory(int id) async {
    await apiClient.delete('/owner/categories/$id');
  }

  /// Riwayat penyesuaian stok satu produk, terbaru dulu.
  Future<List<StockAdjustment>> getAdjustments(int productId) async =>
      _list(
        await apiClient.get('/owner/products/$productId/adjustments'),
        StockAdjustment.fromJson,
      );

  /// Upload foto produk (maks 5 MB). Backend menyimpan ke Cloudinary lalu
  /// menulis `image_url` + `image_public_id` ke baris produk.
  Future<ProductModel> uploadProductImage(
    int productId, {
    required List<int> bytes,
    required String filename,
    String? contentType,
  }) async =>
      _one(
        await apiClient.uploadFile(
          '/owner/products/$productId/image',
          field: 'image',
          bytes: bytes,
          filename: filename,
          contentType: contentType,
        ),
        ProductModel.fromJson,
      );

  Future<ProductModel> deleteProductImage(int productId) async => _one(
        await apiClient.delete('/owner/products/$productId/image'),
        ProductModel.fromJson,
      );

  /// [changeQty] positif menambah stok, negatif mengurangi.
  /// Backend menolak (400) kalau stok akhir akan negatif.
  Future<StockAdjustment> createAdjustment({
    required int productId,
    required int changeQty,
    required String reason,
    String? note,
  }) async =>
      _one(
        await apiClient.post('/owner/stock-adjustments', body: {
          'product_id': productId,
          'change_qty': changeQty,
          'reason': reason,
          'note': note,
        }),
        StockAdjustment.fromJson,
      );
}
