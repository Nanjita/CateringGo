import 'package:flutter_test/flutter_test.dart';
import 'package:pesanan_katering/models/menu_paket.dart';
import 'package:pesanan_katering/models/pesanan.dart';

void main() {
  group('MenuPaket', () {
    const menu = MenuPaket(
      id: 1,
      nama: 'Paket Nasi Box A',
      isi: 'Nasi, ayam bakar, sayur asem, sambal, buah',
      hargaPerPorsi: 25000,
      fotoPath: '/data/foto_menu/menu_1.jpg',
    );

    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final map = menu.toMap();

      expect(map, {
        'id': 1,
        'nama': 'Paket Nasi Box A',
        'isi': 'Nasi, ayam bakar, sayur asem, sambal, buah',
        'harga_per_porsi': 25000,
        'foto_path': '/data/foto_menu/menu_1.jpg',
      });
      expect(MenuPaket.fromMap(map), menu);
    });

    test('fotoPath boleh kosong dan id baru tidak ikut di toMap', () {
      const baru = MenuPaket(nama: 'Paket B', isi: 'Nasi', hargaPerPorsi: 20000);
      final map = baru.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map['foto_path'], isNull);
      expect(MenuPaket.fromMap({...map, 'id': 7}).fotoPath, isNull);
    });

    test('copyWith hanya mengubah field yang diminta', () {
      final ubah = menu.copyWith(hargaPerPorsi: 27000);

      expect(ubah.hargaPerPorsi, 27000);
      expect(ubah.id, 1);
      expect(ubah.nama, menu.nama);
      expect(ubah.fotoPath, menu.fotoPath);
    });

    test('copyWith bisa menghapus foto', () {
      expect(menu.copyWith(tanpaFoto: true).fotoPath, isNull);
    });
  });

  group('Pesanan', () {
    final pesanan = Pesanan(
      id: 3,
      namaPemesan: 'Bu Sari',
      tanggalAcara: DateTime(2026, 12, 12),
      menuId: 1,
      hargaPerPorsi: 25000,
      jumlahPorsi: 50,
      jarakKm: 8.5,
      status: StatusPesanan.dimasak,
      tanggalDibuat: DateTime(2026, 12, 4, 9, 15, 30),
    );

    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final map = pesanan.toMap();

      expect(map, {
        'id': 3,
        'nama_pemesan': 'Bu Sari',
        'tanggal_acara': '2026-12-12',
        'menu_id': 1,
        'harga_per_porsi': 25000,
        'jumlah_porsi': 50,
        'jarak_km': 8.5,
        'status': 'dimasak',
        'tanggal_dibuat': '2026-12-04T09:15:30.000',
      });
      expect(Pesanan.fromMap(map), pesanan);
    });

    test('tanggal acara disimpan tanpa jam', () {
      final denganJam = pesanan.copyWith(
        tanggalAcara: DateTime(2026, 1, 5, 14, 45),
      );

      expect(denganJam.toMap()['tanggal_acara'], '2026-01-05');
      expect(
        Pesanan.fromMap(denganJam.toMap()).tanggalAcara,
        DateTime(2026, 1, 5),
      );
    });

    test('jarak bulat dari database (int) tetap terbaca sebagai double', () {
      final map = {...pesanan.toMap(), 'jarak_km': 8};

      expect(Pesanan.fromMap(map).jarakKm, 8.0);
    });

    test('copyWith hanya mengubah field yang diminta', () {
      final ubah = pesanan.copyWith(status: StatusPesanan.selesai);

      expect(ubah.status, StatusPesanan.selesai);
      expect(ubah.id, 3);
      expect(ubah.namaPemesan, 'Bu Sari');
      expect(ubah.jumlahPorsi, 50);
      expect(ubah.tanggalDibuat, pesanan.tanggalDibuat);
    });
  });

  group('StatusPesanan', () {
    test('punya 5 status berurutan dengan label Indonesia', () {
      expect(
        StatusPesanan.values.map((s) => s.label).toList(),
        ['Baru', 'Dikonfirmasi', 'Dimasak', 'Dikirim', 'Selesai'],
      );
    });

    test('status tidak dikenal dari database dibaca sebagai baru', () {
      expect(StatusPesanan.dariNama('aneh'), StatusPesanan.baru);
      expect(StatusPesanan.dariNama('dikirim'), StatusPesanan.dikirim);
    });
  });
}
