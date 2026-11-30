import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
);

/// Format angka Rupiah, mis. 49000 -> "Rp49.000".
///
/// Angka tabular diaktifkan di [AppType.number]; format ini memakai `intl`
/// supaya pemisah ribuan mengikuti locale Indonesia (titik).
String formatRupiah(num value) => _rupiah.format(value);

/// Format tanggal-waktu singkat, mis. "21 Nov 2026, 20.30".
String formatTanggal(DateTime? value) {
  if (value == null) return '';
  return DateFormat('dd MMM yyyy, HH.mm').format(value);
}

/// Format rentang tanggal untuk query report backend (yyyy-mm-dd).
String formatTanggalQuery(DateTime value) =>
    DateFormat('yyyy-MM-dd').format(value);
