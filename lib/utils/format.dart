import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
);

String formatRupiah(int nilai) => _rupiah.format(nilai);

/// Contoh: Sab, 12 Des 2026
String formatTanggal(DateTime tanggal) {
  return DateFormat('EEE, d MMM yyyy', 'id_ID').format(tanggal);
}

/// Contoh: Sabtu, 12 Desember 2026
String formatTanggalPanjang(DateTime tanggal) {
  return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(tanggal);
}

/// Contoh: 5,2 km
String formatJarak(double km) {
  return '${NumberFormat.decimalPattern('id_ID').format(km)} km';
}

/// Teks jarak untuk diisi kembali ke kolom input saat edit.
/// Contoh: 8.0 -> "8", 5.2 -> "5,2" (tanpa pemisah ribuan).
String teksJarakInput(double km) {
  final teks = km == km.truncateToDouble() ? '${km.toInt()}' : '$km';
  return teks.replaceAll('.', ',');
}
