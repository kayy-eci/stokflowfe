import '../../../../core/utils/json.dart';

/// Satu paket langganan dari `GET /owner/plans`.
class PlanModel {
  PlanModel({
    required this.id,
    required this.code,
    required this.name,
    required this.tier,
    required this.price,
    required this.durationDays,
  });

  final int id;
  final String code;
  final String name;
  final String tier;
  final num price;
  final int durationDays;

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
        id: asInt(json['id']),
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        tier: json['tier']?.toString() ?? 'pro',
        price: asNum(json['price']),
        durationDays: asInt(json['duration_days']),
      );
}

/// Langganan aktif / riwayat, dari `GET /owner/subscription`.
class SubscriptionModel {
  SubscriptionModel({
    required this.id,
    required this.planName,
    required this.status,
    required this.startedAt,
    required this.expiresAt,
  });

  final int id;
  final String planName;
  final String status;
  final DateTime? startedAt;
  final DateTime? expiresAt;

  bool get isActive =>
      status == 'active' &&
      expiresAt != null &&
      expiresAt!.isAfter(DateTime.now());

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionModel(
        id: asInt(json['id']),
        planName: json['plan_name']?.toString() ?? '-',
        status: json['status']?.toString() ?? 'expired',
        startedAt: asDateTime(json['started_at']),
        expiresAt: asDateTime(json['expires_at']),
      );
}

/// Metode bayar paket — nilainya harus sama dengan enum
/// `plan_payment_method` di database.
enum PlanPaymentMethod {
  qris('qris', 'QRIS'),
  va('va', 'Virtual Account'),
  ewallet('ewallet', 'E-wallet');

  const PlanPaymentMethod(this.value, this.label);
  final String value;
  final String label;

  /// Label tampilan untuk nilai yang disimpan backend. Nilai yang tidak
  /// dikenal dikembalikan apa adanya supaya tidak menyembunyikan data.
  static String labelFor(String value) {
    for (final m in PlanPaymentMethod.values) {
      if (m.value == value) return m.label;
    }
    return value;
  }
}

/// Tagihan `pending` dari `POST /owner/payments`, termasuk instruksi bayar.
class PaymentModel {
  PaymentModel({
    required this.id,
    required this.planId,
    required this.reference,
    required this.amount,
    required this.method,
    required this.status,
    this.planName,
    this.paidAt,
    this.createdAt,
    this.instructionLabel,
    this.instructionValue,
  });

  final int id;
  final int planId;
  final String reference;
  final num amount;
  final String method;
  final String status;
  final String? planName;
  final DateTime? paidAt;
  final DateTime? createdAt;
  final String? instructionLabel;
  final String? instructionValue;

  bool get isPaid => status == 'paid';

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final instructions = json['instructions'];
    String? label;
    String? value;
    if (instructions is Map) {
      label = instructions['label']?.toString();
      value = instructions['value']?.toString();
    }
    return PaymentModel(
      id: asInt(json['id']),
      planId: asInt(json['plan_id']),
      reference: json['reference']?.toString() ?? '',
      amount: asNum(json['amount']),
      method: json['method']?.toString() ?? 'qris',
      status: json['status']?.toString() ?? 'pending',
      planName: json['plan_name']?.toString(),
      paidAt: asDateTime(json['paid_at']),
      createdAt: asDateTime(json['created_at']),
      instructionLabel: label,
      instructionValue: value,
    );
  }
}
