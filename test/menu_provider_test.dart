import 'package:flutter_test/flutter_test.dart';
import 'package:pesanan_katering/models/menu_paket.dart';
import 'package:pesanan_katering/models/pesanan.dart';
import 'package:pesanan_katering/providers/menu_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'bantuan/uji.dart';

void main() {
  late DatabaseUji db;
  late FotoUji foto;
  late MenuProvider provider;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    db = DatabaseUji();
    foto = FotoUji();
    provider = MenuProvider(db, foto);
  });

  tearDown(() => db.tutup());

  const menuA = MenuPaket(
    nama: 'Paket Nasi Box A',
    isi: 'Nasi, ayam bakar, sayur asem',
    hargaPerPorsi: 25000,
  );

  group('muat', () {
    test('awalnya memuat, lalu siap berisi menu dari database', () async {
      expect(provider.status, StatusMuat.memuat);
      await db.tambahMenu(menuA);

      await provider.muat();

      expect(provider.status, StatusMuat.siap);
      expect(provider.daftar.single.nama, 'Paket Nasi Box A');
    });

    test('database error menghasilkan status error, coba lagi memuat ulang',
        () async {
      db.gagalMuat = true;
      await provider.muat();
      expect(provider.status, StatusMuat.error);
      expect(provider.pesanError, isNotNull);

      db.gagalMuat = false;
      await provider.muat();
      expect(provider.status, StatusMuat.siap);
      expect(provider.pesanError, isNull);
    });
  });

  group('simpan', () {
    test('menu baru tanpa foto tersimpan dan masuk daftar', () async {
      await provider.muat();

      final error = await provider.simpan(menuA);

      expect(error, isNull);
      expect(provider.daftar.single.id, isNotNull);
      expect(foto.disalin, isEmpty);
    });

    test('foto baru disalin ke dokumen, path salinan yang disimpan', () async {
      await provider.muat();

      await provider.simpan(menuA, fotoBaruSementara: '/cache/pick.jpg');

      expect(provider.daftar.single.fotoPath, foto.disalin.single);
      expect((await db.ambilSemuaMenu()).single.fotoPath, foto.disalin.single);
    });

    test('ganti foto: file lama dihapus setelah simpan berhasil', () async {
      await db.tambahMenu(menuA.copyWith(fotoPath: '/dokumen/lama.jpg'));
      await provider.muat();
      final menu = provider.daftar.single;

      final error = await provider.simpan(
        menu.copyWith(nama: 'Paket A Spesial'),
        fotoBaruSementara: '/cache/baru.jpg',
      );

      expect(error, isNull);
      expect(provider.daftar.single.fotoPath, foto.disalin.single);
      expect(provider.daftar.single.nama, 'Paket A Spesial');
      expect(foto.dihapus, ['/dokumen/lama.jpg']);
    });

    test('hapus foto: fotoPath kosong dan file lama dihapus', () async {
      await db.tambahMenu(menuA.copyWith(fotoPath: '/dokumen/lama.jpg'));
      await provider.muat();

      await provider.simpan(provider.daftar.single, hapusFoto: true);

      expect(provider.daftar.single.fotoPath, isNull);
      expect(foto.dihapus, ['/dokumen/lama.jpg']);
    });

    test('ubah tanpa menyentuh foto tidak menghapus file apa pun', () async {
      await db.tambahMenu(menuA.copyWith(fotoPath: '/dokumen/lama.jpg'));
      await provider.muat();

      await provider.simpan(provider.daftar.single.copyWith(hargaPerPorsi: 30000));

      expect(provider.daftar.single.fotoPath, '/dokumen/lama.jpg');
      expect(foto.dihapus, isEmpty);
    });

    test('simpan gagal: foto lama tetap, salinan foto baru dibersihkan',
        () async {
      await db.tambahMenu(menuA.copyWith(fotoPath: '/dokumen/lama.jpg'));
      await provider.muat();
      db.gagalSimpan = true;

      final error = await provider.simpan(
        provider.daftar.single,
        fotoBaruSementara: '/cache/baru.jpg',
      );

      expect(error, 'Gagal menyimpan menu. Coba lagi.');
      expect(foto.dihapus, [foto.disalin.single]);
      expect(foto.dihapus, isNot(contains('/dokumen/lama.jpg')));
      expect(provider.daftar.single.fotoPath, '/dokumen/lama.jpg');
    });

    test('data tidak valid ditolak tanpa menyentuh database', () async {
      await provider.muat();

      expect(
        await provider.simpan(menuA.copyWith(hargaPerPorsi: 0)),
        'Harga harus lebih dari 0',
      );
      expect(
        await provider.simpan(menuA.copyWith(nama: '  ')),
        'Nama menu wajib diisi',
      );
      expect(
        await provider.simpan(menuA.copyWith(isi: '')),
        'Isi paket wajib diisi',
      );
      expect(await db.ambilSemuaMenu(), isEmpty);
    });
  });

  group('hapus', () {
    test('menu yang masih dipakai pesanan ditolak dengan alasan', () async {
      final menu = await db.tambahMenu(menuA.copyWith(fotoPath: '/dokumen/a.jpg'));
      await db.tambahPesanan(Pesanan(
        namaPemesan: 'Bu Sari',
        tanggalAcara: DateTime(2026, 12, 12),
        menuId: menu.id!,
        hargaPerPorsi: 25000,
        jumlahPorsi: 50,
        jarakKm: 0,
        tanggalDibuat: DateTime(2026, 12, 4),
      ));
      await provider.muat();

      final error = await provider.hapus(menu);

      expect(error, 'Menu tidak bisa dihapus karena masih dipakai 1 pesanan.');
      expect(provider.daftar, hasLength(1));
      expect(foto.dihapus, isEmpty);
    });

    test('menu yang tidak dipakai terhapus beserta file fotonya', () async {
      final menu = await db.tambahMenu(menuA.copyWith(fotoPath: '/dokumen/a.jpg'));
      await provider.muat();

      final error = await provider.hapus(menu);

      expect(error, isNull);
      expect(provider.daftar, isEmpty);
      expect(foto.dihapus, ['/dokumen/a.jpg']);
    });
  });

  test('cari mengembalikan menu berdasarkan id', () async {
    final menu = await db.tambahMenu(menuA);
    await provider.muat();

    expect(provider.cari(menu.id!), menu);
    expect(provider.cari(999), isNull);
  });
}
