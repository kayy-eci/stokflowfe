/// Metode pembayaran order — nilainya harus sama dengan enum
/// `order_payment_method` di database backend.
enum PaymentMethod {
  cash('tunai', 'Tunai'),
  qris('qris', 'QRIS'),
  transfer('transfer', 'Transfer');

  const PaymentMethod(this.value, this.label);

  final String value;
  final String label;

  bool get needsCash => this == PaymentMethod.cash;

  static PaymentMethod fromValue(String? value) {
    for (final m in PaymentMethod.values) {
      if (m.value == value) return m;
    }
    return PaymentMethod.cash;
  }
}
