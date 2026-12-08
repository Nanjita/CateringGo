import 'package:flutter_test/flutter_test.dart';
import 'package:pesanan_katering/models/menu_paket.dart';
import 'package:pesanan_katering/models/pesanan.dart';
import 'package:pesanan_katering/providers/pesanan_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'bantuan/uji.dart';

void main() {
  late DatabaseUji db;
  late PesananProvider provider;
  late MenuPaket menuA;
  late MenuPaket menuB;
  final sekarang = DateTime(2026, 12, 4, 10);

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = DatabaseUji();
    provider = PesananProvider(db, jam: () => sekarang);
    menuA = await db.tambahMenu(const MenuPaket(
      nama: 'Paket A',
      isi: 'Nasi, ayam bakar',
      hargaPerPorsi: 25000,
    ));
    menuB = await db.tambahMenu(const MenuPaket(
      nama: 'Paket B',
      isi: 'Nasi, rendang',
      hargaPerPorsi: 30000,
    ));
  });

  tearDown(() => db.tutup());

  Pesanan pesananBaru({
    DateTime? tanggalAcara,
    int jumlahPorsi = 50,
    double jarakKm = 8,
    String nama = 'Bu Sari',
  }) {
    // Harga dan tanggal dibuat sengaja diisi asal: provider yang mengisinya.
    return Pesanan(
      namaPemesan: nama,
      tanggalAcara: tanggalAcara ?? DateTime(2026, 12, 12),
      menuId: 0,
      hargaPerPorsi: 0,
      jumlahPorsi: jumlahPorsi,
      jarakKm: jarakKm,
      tanggalDibuat: DateTime(2000),
    );
  }

  group('muat', () {
    test('database error menghasilkan status error, coba lagi berhasil',
        () async {
      db.gagalMuat = true;
      await provider.muat();
      expect(provider.status, StatusMuat.error);
      expect(provider.pesanError, isNotNull);

      db.gagalMuat = false;
      await provider.muat();
      expect(provider.status, StatusMuat.siap);
    });
  });

  group('simpan pesanan baru', () {
    test('harga menu disalin, status baru, tanggal dibuat = sekarang',
        () async {
      await provider.muat();

      final error = await provider.simpan(pesananBaru(), menuA);

      expect(error, isNull);
      final tersimpan = provider.daftar.single;
      expect(tersimpan.menuId, menuA.id);
      expect(tersimpan.hargaPerPorsi, 25000);
      expect(tersimpan.status, StatusPesanan.baru);
      expect(tersimpan.tanggalDibuat, sekarang);
      expect(tersimpan.namaPemesan, 'Bu Sari');
    });

    test('data tidak valid ditolak dan tidak disimpan', () async {
      await provider.muat();

      expect(
        await provider.simpan(pesananBaru(jumlahPorsi: 15), menuA),
        'Pesanan minimal 20 porsi',
      );
      expect(
        await provider.simpan(
          pesananBaru(tanggalAcara: DateTime(2026, 12, 5)),
          menuA,
        ),
        'Tanggal acara minimal 2 hari dari sekarang',
      );
      expect(
        await provider.simpan(pesananBaru(nama: ' '), menuA),
        'Nama pemesan wajib diisi',
      );
      expect(
        await provider.simpan(pesananBaru(jarakKm: -1), menuA),
        'Jarak tidak boleh negatif',
      );
      expect(await db.ambilSemuaPesanan(), isEmpty);
    });

    test('gagal simpan ke database mengembalikan pesan', () async {
      await provider.muat();
      db.gagalSimpan = true;

      expect(
        await provider.simpan(pesananBaru(), menuA),
        'Gagal menyimpan pesanan. Coba lagi.',
      );
    });
  });

  group('edit pesanan', () {
    late Pesanan lama;

    setUp(() async {
      await provider.muat();
      await provider.simpan(pesananBaru(), menuA);
      lama = provider.daftar.single;
    });

    test('menu sama: harga lama dipertahankan walau harga menu sudah naik',
        () async {
      final menuNaik = menuA.copyWith(hargaPerPorsi: 40000);

      await provider.simpan(lama.copyWith(jumlahPorsi: 60), menuNaik);

      final hasil = provider.daftar.single;
      expect(hasil.jumlahPorsi, 60);
      expect(hasil.hargaPerPorsi, 25000);
    });

    test('menu diganti: harga menu baru disalin', () async {
      await provider.simpan(lama, menuB);

      final hasil = provider.daftar.single;
      expect(hasil.menuId, menuB.id);
      expect(hasil.hargaPerPorsi, 30000);
    });

    test('status dan tanggal dibuat tidak berubah saat diedit', () async {
      await provider.ubahStatus(lama.id!, StatusPesanan.dimasak);
      final setelahStatus = provider.daftar.single;

      await provider.simpan(
        setelahStatus.copyWith(
          status: StatusPesanan.baru,
          tanggalDibuat: DateTime(2000),
        ),
        menuA,
      );

      expect(provider.daftar.single.status, StatusPesanan.dimasak);
      expect(provider.daftar.single.tanggalDibuat, sekarang);
    });

    test('tanggal acara tidak diubah: tidak divalidasi ulang', () async {
      // Besoknya admin mengedit porsi; acara tinggal 1 hari lagi.
      final besok = PesananProvider(db, jam: () => DateTime(2026, 12, 11));
      await besok.muat();

      final error = await besok.simpan(
        besok.daftar.single.copyWith(jumlahPorsi: 70),
        menuA,
      );

      expect(error, isNull);
      expect(besok.daftar.single.jumlahPorsi, 70);
    });

    test('tanggal acara diubah: tetap minimal hari ini + 2', () async {
      final error = await provider.simpan(
        lama.copyWith(tanggalAcara: DateTime(2026, 12, 5)),
        menuA,
      );

      expect(error, 'Tanggal acara minimal 2 hari dari sekarang');
      expect(provider.daftar.single.tanggalAcara, DateTime(2026, 12, 12));
    });
  });

  group('status dan hapus', () {
    test('ubahStatus tersimpan ke database', () async {
      await provider.muat();
      await provider.simpan(pesananBaru(), menuA);
      final id = provider.daftar.single.id!;

      await provider.ubahStatus(id, StatusPesanan.dikirim);

      expect(provider.cari(id)!.status, StatusPesanan.dikirim);
      expect((await db.ambilSemuaPesanan()).single.status, StatusPesanan.dikirim);
    });

    test('hapus menghilangkan pesanan', () async {
      await provider.muat();
      await provider.simpan(pesananBaru(), menuA);

      final error = await provider.hapus(provider.daftar.single.id!);

      expect(error, isNull);
      expect(provider.daftar, isEmpty);
      expect(await db.ambilSemuaPesanan(), isEmpty);
    });
  });

  group('tampilan data', () {
    setUp(() async {
      await provider.muat();
      await provider.simpan(
        pesananBaru(tanggalAcara: DateTime(2026, 12, 20), jumlahPorsi: 30),
        menuA,
      );
      await provider.simpan(
        pesananBaru(tanggalAcara: DateTime(2026, 12, 12), jumlahPorsi: 40),
        menuA,
      );
      await provider.simpan(
        pesananBaru(tanggalAcara: DateTime(2026, 12, 12), jumlahPorsi: 100),
        menuB,
      );
    });

    test('daftar diurutkan dari tanggal acara terdekat', () {
      expect(
        provider.daftar.map((p) => p.tanggalAcara.day).toList(),
        [12, 12, 20],
      );
    });

    test('pesananPadaTanggal dan perTanggal untuk kalender', () {
      expect(provider.pesananPadaTanggal(DateTime(2026, 12, 12)), hasLength(2));
      expect(provider.pesananPadaTanggal(DateTime(2026, 12, 13)), isEmpty);
      expect(
        provider.perTanggal.keys,
        unorderedEquals([DateTime(2026, 12, 12), DateTime(2026, 12, 20)]),
      );
    });

    test('indeksAcaraLewat memakai jam provider', () async {
      // Semua pesanan di setUp masih mendatang.
      expect(provider.indeksAcaraLewat, -1);

      // Tanggal 14: pesanan tanggal 20 masih mendatang, dua pesanan
      // tanggal 12 sudah lewat dan berada di bawah.
      final nanti = PesananProvider(db, jam: () => DateTime(2026, 12, 14));
      await nanti.muat();
      expect(nanti.indeksAcaraLewat, 1);
    });

    test('ringkasan beranda memakai jam provider', () async {
      expect(provider.ringkasan.totalPesanan, 3);
      expect(provider.ringkasan.totalPorsi, 170);
      expect(provider.ringkasan.jumlahPerStatus[StatusPesanan.baru], 3);
      expect(
        provider.ringkasan.pesananTerdekat.map((p) => p.tanggalAcara.day),
        [12, 12, 20],
      );

      // Tanggal 14: dua pesanan tanggal 12 sudah lewat, tidak jadi terdekat.
      final nanti = PesananProvider(db, jam: () => DateTime(2026, 12, 14));
      await nanti.muat();
      expect(
        nanti.ringkasan.pesananTerdekat.map((p) => p.tanggalAcara.day),
        [20],
      );
      expect(nanti.ringkasan.totalPesanan, 3);
    });

    test('ringkasan beranda ikut berubah setelah ubah status dan hapus',
        () async {
      final id = provider.daftar.first.id!;

      await provider.ubahStatus(id, StatusPesanan.selesai);

      expect(provider.ringkasan.jumlahPerStatus[StatusPesanan.selesai], 1);
      expect(provider.ringkasan.jumlahPerStatus[StatusPesanan.baru], 2);
      expect(provider.ringkasan.pesananTerdekat, hasLength(2));
      expect(provider.ringkasan.pendapatanSelesai, greaterThan(0));

      await provider.hapus(id);

      expect(provider.ringkasan.totalPesanan, 2);
      expect(provider.ringkasan.jumlahPerStatus[StatusPesanan.selesai], 0);
      expect(provider.ringkasan.pendapatanSelesai, 0);
    });

    test('rekap porsi per menu pada tanggal terpilih', () {
      final rekap = provider.rekap(DateTime(2026, 12, 12));

      expect(rekap.porsiPerMenu, {menuA.id: 40, menuB.id: 100});
      expect(rekap.total, 140);
    });
  });
}
