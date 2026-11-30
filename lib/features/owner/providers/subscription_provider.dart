import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/models/subscription_model.dart';
import '../data/subscription_service.dart';

String _msg(Object e) =>
    e is ApiException ? e.message : 'Tidak dapat menyambung ke server. Coba lagi.';

class SubscriptionNotifier extends ChangeNotifier {
  SubscriptionNotifier(this.service);
  final SubscriptionService service;

  bool loading = false;
  String? error;
  bool get hasError => error != null;

  List<PlanModel> plans = [];
  SubscriptionModel? active;
  List<SubscriptionModel> history = [];
  List<PaymentModel> payments = [];

  /// Semua data paket diambil sekaligus: daftar paket, langganan aktif,
  /// riwayat langganan, dan riwayat pembayaran.
  Future<void> fetch() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        service.getPlans(),
        service.getSubscription(),
        service.getPayments(),
      ]);
      plans = results[0] as List<PlanModel>;
      final sub = results[1]
          as ({SubscriptionModel? active, List<SubscriptionModel> history});
      active = sub.active;
      history = sub.history;
      payments = results[2] as List<PaymentModel>;
    } catch (e) {
      error = _msg(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<PaymentModel?> createPayment({
    required int planId,
    required String method,
  }) async {
    try {
      return await service.createPayment(planId: planId, method: method);
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return null;
    }
  }

  /// Konfirmasi pelunasan simulasi lalu segarkan semua data paket.
  Future<bool> confirmPayment(int paymentId) async {
    try {
      await service.confirmPayment(paymentId);
      await fetch();
      return true;
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return false;
    }
  }
}

final subscriptionServiceProvider = Provider<SubscriptionService>(
  (ref) => SubscriptionService(ref.read(apiClientProvider)),
);

final subscriptionProvider = ChangeNotifierProvider<SubscriptionNotifier>(
  (ref) => SubscriptionNotifier(ref.read(subscriptionServiceProvider)),
);
