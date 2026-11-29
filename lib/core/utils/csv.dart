/// Pembangun CSV sederhana (RFC 4180) tanpa dependency tambahan.
///
/// Dipakai untuk "Export CSV" laporan: hasilnya disalin ke clipboard lalu
/// ditempel ke Excel/Google Sheets. Nilai yang mengandung koma, tanda kutip,
/// atau baris baru dibungkus tanda kutip dan kutipnya digandakan.
String buildCsv(List<String> header, List<List<Object?>> rows) {
  String cell(Object? value) {
    final text = value?.toString() ?? '';
    if (text.contains(',') || text.contains('"') || text.contains('\n')) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }

  final buffer = StringBuffer();
  buffer.writeln(header.map(cell).join(','));
  for (final row in rows) {
    buffer.writeln(row.map(cell).join(','));
  }
  return buffer.toString();
}
