import '../../../core/network/api_client.dart';
import '../../owner/data/models/category_model.dart';
import '../../owner/data/models/product_model.dart';
import 'order_model.dart';

class StaffService {
  StaffService(this.apiClient);
  final ApiClient apiClient;

  Future<List<ProductModel>> getProducts() async {
    final body = await apiClient.get('/staff/products');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    final body = await apiClient.get('/staff/categories');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  /// POST /staff/orders. Body: { items, payment_method, cash_received }.
  /// Backend membalas 400 kalau stok kurang atau uang tunai < total — pesan
  /// itu yang ditampilkan UI.
  Future<Map<String, dynamic>> createOrder(
    List<({int productId, int quantity})> items, {
    required String paymentMethod,
    num? cashReceived,
  }) async {
    return apiClient.post('/staff/orders', body: {
      'items': items
          .map((e) => {'product_id': e.productId, 'quantity': e.quantity})
          .toList(),
      'payment_method': paymentMethod,
      'cash_received': ?cashReceived,
    });
  }

  Future<List<StaffOrder>> getOrders() async {
    final body = await apiClient.get('/staff/orders');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => StaffOrder.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  /// Detail satu order milik staff pemanggil, lengkap dengan item.
  /// Backend membalas 404 untuk order milik staff lain.
  Future<StaffOrder> getOrderDetail(int id) async {
    final body = await apiClient.get('/staff/orders/$id');
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }
    return StaffOrder.fromJson(data);
  }
}
