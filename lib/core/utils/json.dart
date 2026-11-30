/// Konversi angka dari JSON yang aman terhadap nilai string.
///
/// PostgreSQL mengirim kolom `numeric` (harga, total, SUM) sebagai string,
/// sedangkan kolom `integer` sebagai angka. Tanpa helper ini, `as num`
/// melempar error cast saat runtime.
num asNum(Object? value, [num fallback = 0]) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? fallback;
  return fallback;
}

int asInt(Object? value, [int fallback = 0]) => asNum(value, fallback).toInt();

/// Parse tanggal dari ISO string atau epoch seconds.
DateTime? asDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt() * 1000);
  return DateTime.tryParse(value.toString());
}
