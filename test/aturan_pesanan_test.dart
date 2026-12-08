import 'package:flutter_test/flutter_test.dart';
import 'package:pesanan_katering/models/menu_paket.dart';
import 'package:pesanan_katering/models/pesanan.dart';
import 'package:pesanan_katering/services/aturan_pesanan.dart';

void main() {
  group('hitungBiaya', () {
    test('50 porsi x 25.000, jarak 8 km menghasilkan total 1.259.000', () {
      final rincian = hitungBiaya(
        jumlahPorsi: 50,
        hargaPerPorsi: 25000,
        jarakKm: 8,
      );

      expect(rincian.subtotal, 1250000);
      expect(rincian.diskon, 0);
      expect(rincian.ongkir, 9000);
      expect(rincian.total, 1259000);
    });

    test('100 porsi x 25.000, jarak 3 km menghasilkan total 2.375.000', () {
      final rincian = hitungBiaya(
        jumlahPorsi: 100,
        hargaPerPorsi: 25000,
        jarakKm: 3,
      );

      expect(rincian.subtotal, 2500000);
      expect(rincian.diskon, 125000);
      expect(rincian.ongkir, 0);
      expect(rincian.total, 2375000);
    });

    test('99 porsi tidak mendapat diskon', () {
      final rincian = hitungBiaya(
        jumlahPorsi: 99,
        hargaPerPorsi: 25000,
        jarakKm: 0,
      );

      expect(rincian.diskon, 0);
      expect(rincian.total, 2475000);
    });

    test('diskon hanya dihitung dari harga makanan, bukan ongkir', () {
      final rincian = hitungBiaya(
        jumlahPorsi: 100,
        hargaPerPorsi: 25000,
        jarakKm: 8,
      );

      expect(rincian.diskon, 125000);
      expect(rincian.ongkir, 9000);
      expect(rincian.total, 2384000);
    });

    test('jarak 0 km dan 5 km ongkirnya 0', () {
      expect(
        hitungBiaya(jumlahPorsi: 20, hargaPerPorsi: 10000, jarakKm: 0).ongkir,
        0,
      );
      expect(
        hitungBiaya(jumlahPorsi: 20, hargaPerPorsi: 10000, jarakKm: 5).ongkir,
        0,
      );
    });

    test('jarak 5,2 km ongkirnya 3.000 (kelebihan dibulatkan ke atas)', () {
      expect(
        hitungBiaya(jumlahPorsi: 20, hargaPerPorsi: 10000, jarakKm: 5.2)
            .ongkir,
        3000,
      );
    });

    test('jarak 6,1 km ongkirnya 6.000', () {
      expect(
        hitungBiaya(jumlahPorsi: 20, hargaPerPorsi: 10000, jarakKm: 6.1)
            .ongkir,
        6000,
      );
    });

    test('DP dari total 1.259.000 adalah 629.500', () {
      final rincian = hitungBiaya(
        jumlahPorsi: 50,
        hargaPerPorsi: 25000,
        jarakKm: 8,
      );

      expect(rincian.dp, 629500);
      expect(rincian.pelunasan, 629500);
    });

    test('total ganjil: DP dibulatkan dan DP + pelunasan tetap sama dengan total',
        () {
      // 21 x 1.001 = 21.021 (ganjil)
      final rincian = hitungBiaya(
        jumlahPorsi: 21,
        hargaPerPorsi: 1001,
        jarakKm: 0,
      );

      expect(rincian.total, 21021);
      expect(rincian.dp, 10511);
      expect(rincian.pelunasan, 10510);
      expect(rincian.dp + rincian.pelunasan, rincian.total);
    });
  });

  group('validasiPorsi', () {
    test('15 porsi ditolak', () {
      expect(validasiPorsi('15'), 'Pesanan minimal 20 porsi');
    });

    test('20 porsi diterima', () {
      expect(validasiPorsi('20'), isNull);
    });

    test('kosong dan bukan angka bulat ditolak', () {
      expect(validasiPorsi(''), 'Jumlah porsi wajib diisi');
      expect(validasiPorsi('   '), 'Jumlah porsi wajib diisi');
      expect(validasiPorsi('dua puluh'), 'Jumlah porsi harus angka bulat');
      expect(validasiPorsi('20.5'), 'Jumlah porsi harus angka bulat');
    });
  });

  group('validasiJarak', () {
    test('0 km dan desimal dengan koma diterima', () {
      expect(validasiJarak('0'), isNull);
      expect(validasiJarak('5,2'), isNull);
      expect(validasiJarak('5.2'), isNull);
    });

    test('negatif, kosong, dan bukan angka ditolak', () {
      expect(validasiJarak('-1'), 'Jarak tidak boleh negatif');
      expect(validasiJarak(''), 'Jarak wajib diisi');
      expect(validasiJarak('jauh'), 'Jarak harus berupa angka');
      expect(validasiJarak('Infinity'), 'Jarak harus berupa angka');
      expect(validasiJarak('NaN'), 'Jarak harus berupa angka');
    });

    test('bacaJarak mengubah koma menjadi titik', () {
      expect(bacaJarak('5,2'), 5.2);
      expect(bacaJarak(' 8 '), 8);
      expect(bacaJarak('abc'), isNull);
    });
  });

  group('validasiHarga', () {
    test('harga lebih dari 0 diterima', () {
      expect(validasiHarga('25000'), isNull);
    });

    test('harga 0, kosong, dan bukan angka bulat ditolak', () {
      expect(validasiHarga('0'), 'Harga harus lebih dari 0');
      expect(validasiHarga('-5000'), 'Harga harus lebih dari 0');
      expect(validasiHarga(''), 'Harga per porsi wajib diisi');
      expect(validasiHarga('25rb'), 'Harga harus angka bulat');
    });
  });

  group('validasiWajib', () {
    test('teks kosong atau hanya spasi ditolak dengan nama field', () {
      expect(validasiWajib('', 'Nama pemesan'), 'Nama pemesan wajib diisi');
      expect(validasiWajib('   ', 'Nama menu'), 'Nama menu wajib diisi');
      expect(validasiWajib(null, 'Isi paket'), 'Isi paket wajib diisi');
      expect(validasiWajib('Bu Sari', 'Nama pemesan'), isNull);
    });
  });

  group('validasiTanggalAcara', () {
    final sekarang = DateTime(2026, 12, 4, 10, 30);
    const pesanMinimal = 'Tanggal acara minimal 2 hari dari sekarang';

    test('acara besok ditolak', () {
      expect(
        validasiTanggalAcara(DateTime(2026, 12, 5), sekarang: sekarang),
        pesanMinimal,
      );
    });

    test('acara hari ini ditolak', () {
      expect(
        validasiTanggalAcara(DateTime(2026, 12, 4), sekarang: sekarang),
        pesanMinimal,
      );
    });

    test('acara hari ini + 2 diterima', () {
      expect(
        validasiTanggalAcara(DateTime(2026, 12, 6), sekarang: sekarang),
        isNull,
      );
    });

    test('hanya tanggal yang dibandingkan, jam diabaikan', () {
      final hampirTengahMalam = DateTime(2026, 12, 4, 23, 59);
      expect(
        validasiTanggalAcara(
          DateTime(2026, 12, 6, 0, 0),
          sekarang: hampirTengahMalam,
        ),
        isNull,
      );
      expect(
        validasiTanggalAcara(
          DateTime(2026, 12, 5, 23, 59),
          sekarang: DateTime(2026, 12, 4, 0, 1),
        ),
        pesanMinimal,
      );
    });

    test('pergantian bulan dan tahun dihitung benar', () {
      final akhirTahun = DateTime(2026, 12, 30, 8);
      expect(
        validasiTanggalAcara(DateTime(2027, 1, 1), sekarang: akhirTahun),
        isNull,
      );
      expect(
        validasiTanggalAcara(DateTime(2026, 12, 31), sekarang: akhirTahun),
        pesanMinimal,
      );
    });

    test('tanggal kosong ditolak', () {
      expect(
        validasiTanggalAcara(null, sekarang: sekarang),
        'Tanggal acara wajib dipilih',
      );
    });

    test('saat edit, tanggal yang tidak diubah tidak divalidasi ulang', () {
      // Pesanan lama untuk besok (atau yang sudah lewat) tetap boleh disimpan
      expect(
        validasiTanggalAcara(
          DateTime(2026, 12, 5),
          sekarang: sekarang,
          tanggalLama: DateTime(2026, 12, 5),
        ),
        isNull,
      );
      expect(
        validasiTanggalAcara(
          DateTime(2026, 11, 20),
          sekarang: sekarang,
          tanggalLama: DateTime(2026, 11, 20),
        ),
        isNull,
      );
    });

    test('saat edit, tanggal yang diubah tetap minimal hari ini + 2', () {
      expect(
        validasiTanggalAcara(
          DateTime(2026, 12, 5),
          sekarang: sekarang,
          tanggalLama: DateTime(2026, 12, 20),
        ),
        pesanMinimal,
      );
      expect(
        validasiTanggalAcara(
          DateTime(2026, 12, 6),
          sekarang: sekarang,
          tanggalLama: DateTime(2026, 12, 20),
        ),
        isNull,
      );
    });

    test('saat edit, tanggal dan bulan sama tapi tahun beda dianggap diubah', () {
      expect(
        validasiTanggalAcara(
          DateTime(2026, 12, 5),
          sekarang: sekarang,
          tanggalLama: DateTime(2025, 12, 5),
        ),
        pesanMinimal,
      );
    });
  });

  Pesanan buatPesanan({
    required int id,
    required DateTime tanggalAcara,
    int menuId = 1,
    int jumlahPorsi = 20,
    double jarakKm = 0,
    StatusPesanan status = StatusPesanan.baru,
  }) {
    return Pesanan(
      id: id,
      namaPemesan: 'Pemesan $id',
      tanggalAcara: tanggalAcara,
      menuId: menuId,
      hargaPerPorsi: 25000,
      jumlahPorsi: jumlahPorsi,
      jarakKm: jarakKm,
      status: status,
      tanggalDibuat: DateTime(2026, 11, 1),
    );
  }

  group('urutkanPesanan', () {
    test('mendatang urut dari yang terdekat, yang sudah lewat di bawah', () {
      final sekarang = DateTime(2026, 12, 10, 15);
      final daftar = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 1)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 20)),
        buatPesanan(id: 3, tanggalAcara: DateTime(2026, 12, 10)),
        buatPesanan(id: 4, tanggalAcara: DateTime(2026, 12, 5)),
        buatPesanan(id: 5, tanggalAcara: DateTime(2026, 12, 12)),
      ];

      final hasil = urutkanPesanan(daftar, sekarang);

      // Hari ini (10) termasuk mendatang.
      expect(hasil.map((p) => p.id).toList(), [3, 5, 2, 4, 1]);
    });

    test('tanggal sama diurutkan berdasarkan id (yang dibuat lebih dulu)', () {
      final sekarang = DateTime(2026, 12, 1);
      final daftar = [
        buatPesanan(id: 9, tanggalAcara: DateTime(2026, 12, 5)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 5)),
      ];

      expect(
        urutkanPesanan(daftar, sekarang).map((p) => p.id).toList(),
        [2, 9],
      );
    });

    test('daftar asli tidak diubah', () {
      final daftar = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 9)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 3)),
      ];

      urutkanPesanan(daftar, DateTime(2026, 12, 1));

      expect(daftar.map((p) => p.id).toList(), [1, 2]);
    });
  });

  group('rekapPorsi', () {
    final daftar = [
      buatPesanan(
        id: 1,
        tanggalAcara: DateTime(2026, 12, 12),
        menuId: 1,
        jumlahPorsi: 50,
        status: StatusPesanan.selesai,
      ),
      buatPesanan(
        id: 2,
        tanggalAcara: DateTime(2026, 12, 12),
        menuId: 2,
        jumlahPorsi: 100,
      ),
      buatPesanan(
        id: 3,
        tanggalAcara: DateTime(2026, 12, 12),
        menuId: 1,
        jumlahPorsi: 30,
        status: StatusPesanan.dikirim,
      ),
      buatPesanan(
        id: 4,
        tanggalAcara: DateTime(2026, 12, 13),
        menuId: 1,
        jumlahPorsi: 70,
      ),
    ];

    test('menjumlah porsi per menu pada tanggal terpilih, semua status', () {
      final rekap = rekapPorsi(daftar, DateTime(2026, 12, 12, 9, 30));

      expect(rekap.porsiPerMenu, {1: 80, 2: 100});
      expect(rekap.total, 180);
    });

    test('tanggal tanpa pesanan menghasilkan rekap kosong', () {
      final rekap = rekapPorsi(daftar, DateTime(2026, 12, 25));

      expect(rekap.porsiPerMenu, isEmpty);
      expect(rekap.total, 0);
    });
  });

  group('kelompokkanPerTanggal', () {
    test('mengelompokkan pesanan per tanggal acara tanpa jam', () {
      final daftar = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 12)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 13)),
        buatPesanan(id: 3, tanggalAcara: DateTime(2026, 12, 12)),
      ];

      final hasil = kelompokkanPerTanggal(daftar);

      expect(hasil.keys, unorderedEquals([
        DateTime(2026, 12, 12),
        DateTime(2026, 12, 13),
      ]));
      expect(hasil[DateTime(2026, 12, 12)]!.map((p) => p.id), [1, 3]);
      expect(hasil[DateTime(2026, 12, 13)]!.map((p) => p.id), [2]);
    });

    test('tanggal acara yang ikut membawa jam tetap masuk tanggal yang sama',
        () {
      final daftar = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 12, 18, 30)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 12)),
      ];

      final hasil = kelompokkanPerTanggal(daftar);

      expect(hasil.keys, [DateTime(2026, 12, 12)]);
      expect(hasil[DateTime(2026, 12, 12)]!.length, 2);
    });
  });

  group('hargaUntukPesanan', () {
    const menuA = MenuPaket(id: 1, nama: 'A', isi: 'x', hargaPerPorsi: 40000);
    const menuB = MenuPaket(id: 2, nama: 'B', isi: 'x', hargaPerPorsi: 30000);
    final lama = buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 12));

    test('pesanan baru memakai harga menu', () {
      expect(hargaUntukPesanan(menu: menuA), 40000);
    });

    test('edit dengan menu sama memakai harga lama', () {
      expect(hargaUntukPesanan(menu: menuA, lama: lama), 25000);
    });

    test('edit dengan menu berbeda memakai harga menu baru', () {
      expect(hargaUntukPesanan(menu: menuB, lama: lama), 30000);
    });
  });

  group('indeksPesananLewat', () {
    final sekarang = DateTime(2026, 12, 10, 15);

    test('mengembalikan posisi pesanan lewat pertama pada daftar terurut', () {
      final terurut = urutkanPesanan([
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 1)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 20)),
        buatPesanan(id: 3, tanggalAcara: DateTime(2026, 12, 10)),
      ], sekarang);

      // Urutan: 3 (hari ini), 2, lalu 1 (sudah lewat)
      expect(indeksPesananLewat(terurut, sekarang), 2);
    });

    test('mengembalikan -1 jika tidak ada pesanan yang lewat', () {
      final terurut = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 10)),
      ];

      expect(indeksPesananLewat(terurut, sekarang), -1);
      expect(indeksPesananLewat([], sekarang), -1);
    });
  });

  group('ringkasanDashboard', () {
    final sekarang = DateTime(2026, 12, 10, 15);

    test('tanpa pesanan semua angka 0 dan 5 status tetap ada', () {
      final ringkasan = ringkasanDashboard([], sekarang);

      expect(ringkasan.totalPesanan, 0);
      expect(ringkasan.totalPorsi, 0);
      expect(ringkasan.pendapatanSelesai, 0);
      expect(ringkasan.perkiraanBerjalan, 0);
      expect(ringkasan.pesananTerdekat, isEmpty);
      expect(ringkasan.jumlahPerStatus.keys, StatusPesanan.values);
      expect(ringkasan.jumlahPerStatus.values, everyElement(0));
    });

    test('menghitung jumlah pesanan per status, status kosong tetap 0', () {
      final daftar = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 12)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 13)),
        buatPesanan(
          id: 3,
          tanggalAcara: DateTime(2026, 12, 14),
          status: StatusPesanan.dimasak,
        ),
        buatPesanan(
          id: 4,
          tanggalAcara: DateTime(2026, 12, 1),
          status: StatusPesanan.selesai,
        ),
        buatPesanan(
          id: 5,
          tanggalAcara: DateTime(2026, 12, 2),
          status: StatusPesanan.selesai,
        ),
        buatPesanan(
          id: 6,
          tanggalAcara: DateTime(2026, 12, 3),
          status: StatusPesanan.selesai,
        ),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.jumlahPerStatus, {
        StatusPesanan.baru: 2,
        StatusPesanan.dikonfirmasi: 0,
        StatusPesanan.dimasak: 1,
        StatusPesanan.dikirim: 0,
        StatusPesanan.selesai: 3,
      });
    });

    test('total pesanan dan total porsi mencakup semua status', () {
      final daftar = [
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 12), jumlahPorsi: 50),
        buatPesanan(
          id: 2,
          tanggalAcara: DateTime(2026, 12, 13),
          jumlahPorsi: 100,
          status: StatusPesanan.dikirim,
        ),
        buatPesanan(
          id: 3,
          tanggalAcara: DateTime(2026, 12, 1),
          jumlahPorsi: 30,
          status: StatusPesanan.selesai,
        ),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.totalPesanan, 3);
      expect(ringkasan.totalPorsi, 180);
    });

    test('pendapatan Selesai memakai total biaya termasuk diskon dan ongkir',
        () {
      // 100 porsi x 25.000, jarak 8 km: 2.500.000 - 125.000 + 9.000.
      final daftar = [
        buatPesanan(
          id: 1,
          tanggalAcara: DateTime(2026, 12, 1),
          jumlahPorsi: 100,
          jarakKm: 8,
          status: StatusPesanan.selesai,
        ),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.pendapatanSelesai, 2384000);
    });

    test('perkiraan hanya dari pesanan belum Selesai, tidak dihitung ganda',
        () {
      final daftar = [
        // 2.384.000
        buatPesanan(
          id: 1,
          tanggalAcara: DateTime(2026, 12, 1),
          jumlahPorsi: 100,
          jarakKm: 8,
          status: StatusPesanan.selesai,
        ),
        // 50 porsi, 8 km: 1.259.000
        buatPesanan(
          id: 2,
          tanggalAcara: DateTime(2026, 12, 12),
          jumlahPorsi: 50,
          jarakKm: 8,
        ),
        // 20 porsi, 0 km: 500.000
        buatPesanan(
          id: 3,
          tanggalAcara: DateTime(2026, 12, 13),
          status: StatusPesanan.dikirim,
        ),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.pendapatanSelesai, 2384000);
      expect(ringkasan.perkiraanBerjalan, 1759000);
      expect(
        ringkasan.pendapatanSelesai + ringkasan.perkiraanBerjalan,
        4143000,
      );
    });

    test('terdekat memuat acara hari ini dan mendatang yang belum Selesai',
        () {
      final daftar = [
        // Hari ini, jam acara sebelum jam sekarang: tetap ikut.
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 10, 8)),
        buatPesanan(id: 2, tanggalAcara: DateTime(2026, 12, 9)),
        buatPesanan(
          id: 3,
          tanggalAcara: DateTime(2026, 12, 11),
          status: StatusPesanan.selesai,
        ),
        buatPesanan(
          id: 4,
          tanggalAcara: DateTime(2026, 12, 11),
          status: StatusPesanan.dimasak,
        ),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.pesananTerdekat.map((p) => p.id), [1, 4]);
    });

    test('terdekat urut dari tanggal terdekat, tanggal sama urut id', () {
      final daftar = [
        buatPesanan(id: 7, tanggalAcara: DateTime(2026, 12, 20)),
        buatPesanan(id: 9, tanggalAcara: DateTime(2026, 12, 11)),
        buatPesanan(id: 3, tanggalAcara: DateTime(2026, 12, 11)),
        buatPesanan(id: 1, tanggalAcara: DateTime(2026, 12, 12)),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.pesananTerdekat.map((p) => p.id), [3, 9, 1, 7]);
    });

    test('terdekat dibatasi 5 pesanan, sisanya tetap terhitung di total', () {
      final daftar = [
        for (var i = 1; i <= 7; i++)
          buatPesanan(id: i, tanggalAcara: DateTime(2026, 12, 10 + i)),
      ];

      final ringkasan = ringkasanDashboard(daftar, sekarang);

      expect(ringkasan.pesananTerdekat.map((p) => p.id), [1, 2, 3, 4, 5]);
      expect(ringkasan.totalPesanan, 7);
    });
  });
}
