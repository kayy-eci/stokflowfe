import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/format.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/models/product_model.dart';
import '../data/reports_service.dart';

class ReportsNotifier extends ChangeNotifier {
  ReportsNotifier(this.service);
  final ReportsService service;

  bool loading = false;
  String? error;
  bool get hasError => error != null;

  DateTime start = DateTime.now().subtract(const Duration(days: 30));
  DateTime end = DateTime.now();

  RevenueSummary? revenue;
  List<TopProduct> topProducts = [];
  List<MarginRow> margins = [];
  List<OrderSummary> orders = [];
  List<ProductModel> lowStock = [];

  String get _s => formatTanggalQuery(start);
  String get _e => formatTanggalQuery(end);

  /// Semua data diambil sekaligus supaya satu spinner untuk satu layar.
  /// Low-stock tidak bergantung rentang tanggal (backend tidak menerima
  /// parameter tanggal untuk endpoint itu).
  Future<void> fetch() async {
    loading = true; error = null; notifyListeners();
    try {
      final r = await service.getRevenue(_s, _e);
      final t = await service.getTopProducts(_s, _e);
      final m = await service.getMargin(_s, _e);
      final l = await service.getLowStock();
      final o = await service.getAllOrders();
      revenue = r; topProducts = t; margins = m; lowStock = l; orders = o;
    } catch (e) {
      error = e is ApiException ? e.message : 'Tidak dapat menyambung ke server. Coba lagi.';
    }
    loading = false; notifyListeners();
  }

  Future<void> setRange(DateTime s, DateTime e) async {
    start = s; end = e; await fetch();
  }
}

final reportsServiceProvider = Provider<ReportsService>((ref) => ReportsService(ref.read(apiClientProvider)));
final reportsProvider = ChangeNotifierProvider<ReportsNotifier>((ref) => ReportsNotifier(ref.read(reportsServiceProvider)));
