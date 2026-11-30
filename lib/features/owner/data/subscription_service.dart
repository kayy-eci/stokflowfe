import '../../../core/network/api_client.dart';
import 'models/subscription_model.dart';

/// Paket langganan & pembayaran simulasi (endpoint `/owner/plans`,
/// `/owner/subscription`, `/owner/payments`).
class SubscriptionService {
  SubscriptionService(this.apiClient);
  final ApiClient apiClient;

  Future<List<PlanModel>> getPlans() async {
    final body = await apiClient.get('/owner/plans');
    final data = body['data'];
    if (data is! List) return [];
    return data
        .map((e) => PlanModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Mengembalikan (aktif, riwayat). Aktif bernilai null untuk paket Gratis.
  Future<({SubscriptionModel? active, List<SubscriptionModel> history})>
      getSubscription() async {
    final body = await apiClient.get('/owner/subscription');
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }
    final activeRaw = data['active'];
    final historyRaw = data['history'];
    return (
      active: activeRaw is Map
          ? SubscriptionModel.fromJson(Map<String, dynamic>.from(activeRaw))
          : null,
      history: [
        if (historyRaw is List)
          for (final raw in historyRaw)
            if (raw is Map)
              SubscriptionModel.fromJson(Map<String, dynamic>.from(raw)),
      ],
    );
  }

  Future<List<PaymentModel>> getPayments() async {
    final body = await apiClient.get('/owner/payments');
    final data = body['data'];
    if (data is! List) return [];
    return data
        .map((e) => PaymentModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Buat tagihan pending. Belum ada gateway — pelunasan lewat [confirmPayment].
  Future<PaymentModel> createPayment({
    required int planId,
    required String method,
  }) async {
    final body = await apiClient.post('/owner/payments', body: {
      'plan_id': planId,
      'method': method,
    });
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }
    return PaymentModel.fromJson(data);
  }

  Future<Map<String, dynamic>> confirmPayment(int paymentId) async {
    return apiClient.post('/owner/payments/$paymentId/confirm');
  }
}
