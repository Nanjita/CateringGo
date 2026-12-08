import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pesanan_katering/utils/format.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('formatRupiah memakai titik sebagai pemisah ribuan', () {
    expect(formatRupiah(1259000), 'Rp1.259.000');
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(-125000), '-Rp125.000');
  });

  test('formatTanggal berbahasa Indonesia', () {
    expect(formatTanggal(DateTime(2026, 12, 12)), 'Sab, 12 Des 2026');
    expect(formatTanggalPanjang(DateTime(2026, 12, 12)), 'Sabtu, 12 Desember 2026');
  });

  test('formatJarak memakai koma desimal', () {
    expect(formatJarak(5.2), '5,2 km');
    expect(formatJarak(8), '8 km');
  });

  test('teksJarakInput tanpa pemisah ribuan dan tanpa ,0', () {
    expect(teksJarakInput(8), '8');
    expect(teksJarakInput(5.2), '5,2');
    expect(teksJarakInput(1234.5), '1234,5');
  });
}
