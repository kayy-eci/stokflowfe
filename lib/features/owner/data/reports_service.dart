import '../../../core/network/api_client.dart';
import '../../../core/utils/json.dart';
import 'models/order_detail_model.dart';
import 'models/product_model.dart';

class RevenueSummary {
  RevenueSummary({required this.totalRevenue, required this.totalOrders});
  final num totalRevenue;
  final int totalOrders;
  factory RevenueSummary.fromJson(Map<String, dynamic> json) => RevenueSummary(
    totalRevenue: asNum(json['total_revenue']),
    totalOrders: asInt(json['total_orders']),
  );
}

class TopProduct {
  TopProduct({required this.id, required this.name, required this.totalSold, required this.totalRevenue});
  final int id; final String name; final int totalSold; final num totalRevenue;
  factory TopProduct.fromJson(Map<String, dynamic> json) => TopProduct(
    id: asInt(json['id']), name: json['name']?.toString() ?? '',
    totalSold: asInt(json['total_sold']),
    totalRevenue: asNum(json['total_revenue']));
}

class MarginRow {
  MarginRow({required this.id, required this.name, required this.totalSold, required this.totalRevenue, required this.totalCost, required this.totalMargin});
  final int id; final String name; final int totalSold; final num totalRevenue; final num totalCost; final num totalMargin;
  factory MarginRow.fromJson(Map<String, dynamic> json) => MarginRow(
    id: asInt(json['id']), name: json['name']?.toString() ?? '',
    totalSold: asInt(json['total_sold']),
    totalRevenue: asNum(json['total_revenue']),
    totalCost: asNum(json['total_cost']),
    totalMargin: asNum(json['total_margin']));
}

class OrderSummary {
  OrderSummary({required this.id, required this.staffId, required this.staffName, required this.totalAmount, required this.createdAt});
  final int id; final int staffId; final String staffName; final num totalAmount; final DateTime? createdAt;
  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
    id: asInt(json['id']),
    staffId: asInt(json['staff_id']),
    staffName: json['staff_name']?.toString() ?? '',
    totalAmount: asNum(json['total_amount']),
    createdAt: asDateTime(json['created_at']));
}

class ReportsService {
  ReportsService(this.apiClient);
  final ApiClient apiClient;

  Future<RevenueSummary> getRevenue(String start, String end) async {
    final body = await apiClient.get('/owner/reports/revenue?start=$start&end=$end');
    final data = body['data'];
    if (data is! Map<String, dynamic>) throw ApiException(400, 'Respons backend tidak valid');
    return RevenueSummary.fromJson(data);
  }

  Future<List<TopProduct>> getTopProducts(String start, String end) async {
    final body = await apiClient.get('/owner/reports/top-products?start=$start&end=$end');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => TopProduct.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<MarginRow>> getMargin(String start, String end) async {
    final body = await apiClient.get('/owner/reports/margin?start=$start&end=$end');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => MarginRow.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<ProductModel>> getLowStock() async {
    final body = await apiClient.get('/owner/reports/low-stock');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<OrderSummary>> getAllOrders() async {
    final body = await apiClient.get('/owner/orders');
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  /// Detail satu order (semua staff) beserta item dan info pembayarannya.
  Future<OwnerOrderDetail> getOrderDetail(int id) async {
    final body = await apiClient.get('/owner/orders/$id');
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }
    return OwnerOrderDetail.fromJson(data);
  }
}
