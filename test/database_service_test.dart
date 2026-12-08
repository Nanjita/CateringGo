import 'package:flutter_test/flutter_test.dart';
import 'package:pesanan_katering/models/menu_paket.dart';
import 'package:pesanan_katering/models/pesanan.dart';
import 'package:pesanan_katering/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService db;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    db = DatabaseService(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });

  tearDown(() => db.tutup());

  const menuA = MenuPaket(
    nama: 'Paket Nasi Box A',
    isi: 'Nasi, ayam bakar, sayur asem',
    hargaPerPorsi: 25000,
  );

  Pesanan pesananUntuk(int menuId) {
    return Pesanan(
      namaPemesan: 'Bu Sari',
      tanggalAcara: DateTime(2026, 12, 12),
      menuId: menuId,
      hargaPerPorsi: 25000,
      jumlahPorsi: 50,
      jarakKm: 8.5,
      tanggalDibuat: DateTime(2026, 12, 4, 9),
    );
  }

  group('menu', () {
    test('tambah, ambil, ubah, dan hapus menu', () async {
      final tersimpan = await db.tambahMenu(menuA);
      expect(tersimpan.id, isNotNull);
      expect(await db.ambilSemuaMenu(), [tersimpan]);

      final diubah = tersimpan.copyWith(
        hargaPerPorsi: 27000,
        fotoPath: '/dok/foto.jpg',
      );
      await db.ubahMenu(diubah);
      expect(await db.ambilSemuaMenu(), [diubah]);

      await db.hapusMenu(tersimpan.id!);
      expect(await db.ambilSemuaMenu(), isEmpty);
    });

    test('daftar menu diurutkan berdasarkan nama', () async {
      await db.tambahMenu(menuA.copyWith(nama: 'Tumpeng Mini'));
      await db.tambahMenu(menuA.copyWith(nama: 'Nasi Kuning'));

      final nama = (await db.ambilSemuaMenu()).map((m) => m.nama).toList();
      expect(nama, ['Nasi Kuning', 'Tumpeng Mini']);
    });

    test('jumlahPesananPakaiMenu menghitung pesanan yang memakai menu', () async {
      final menu = await db.tambahMenu(menuA);
      final lain = await db.tambahMenu(menuA.copyWith(nama: 'Paket B'));
      await db.tambahPesanan(pesananUntuk(menu.id!));
      await db.tambahPesanan(pesananUntuk(menu.id!));

      expect(await db.jumlahPesananPakaiMenu(menu.id!), 2);
      expect(await db.jumlahPesananPakaiMenu(lain.id!), 0);
    });

    test('menu yang dipakai pesanan ditolak dihapus oleh database', () async {
      final menu = await db.tambahMenu(menuA);
      await db.tambahPesanan(pesananUntuk(menu.id!));

      await expectLater(db.hapusMenu(menu.id!), throwsA(anything));
      expect(await db.ambilSemuaMenu(), hasLength(1));
    });
  });

  group('pesanan', () {
    test('tambah, ambil, ubah, ubah status, dan hapus pesanan', () async {
      final menu = await db.tambahMenu(menuA);
      final tersimpan = await db.tambahPesanan(pesananUntuk(menu.id!));
      expect(tersimpan.id, isNotNull);
      expect(await db.ambilSemuaPesanan(), [tersimpan]);

      final diubah = tersimpan.copyWith(jumlahPorsi: 120, jarakKm: 5.2);
      await db.ubahPesanan(diubah);
      expect(await db.ambilSemuaPesanan(), [diubah]);

      await db.ubahStatusPesanan(tersimpan.id!, StatusPesanan.dikirim);
      expect(
        (await db.ambilSemuaPesanan()).single.status,
        StatusPesanan.dikirim,
      );

      await db.hapusPesanan(tersimpan.id!);
      expect(await db.ambilSemuaPesanan(), isEmpty);
    });

    test('pesanan dengan menu yang tidak ada ditolak database', () async {
      await expectLater(db.tambahPesanan(pesananUntuk(999)), throwsA(anything));
    });
  });
}
