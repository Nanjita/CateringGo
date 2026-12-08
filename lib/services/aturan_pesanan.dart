// Aturan bisnis pesanan katering.
// File ini sengaja hanya berisi Dart murni (tanpa import Flutter)
// supaya mudah diuji.

import '../models/menu_paket.dart';
import '../models/pesanan.dart';

const int ongkirPerKm = 3000;
const double jarakGratisKm = 5;
const int batasPorsiDiskon = 100;
const double persenDiskon = 0.05;

class RincianBiaya {
  final int subtotal;
  final int diskon;
  final int ongkir;
  final int total;
  final int dp;
  final int pelunasan;

  const RincianBiaya({
    required this.subtotal,
    required this.diskon,
    required this.ongkir,
    required this.total,
    required this.dp,
    required this.pelunasan,
  });
}

RincianBiaya hitungBiaya({
  required int jumlahPorsi,
  required int hargaPerPorsi,
  required double jarakKm,
}) {
  final subtotal = jumlahPorsi * hargaPerPorsi;
  final diskon =
      jumlahPorsi >= batasPorsiDiskon ? (subtotal * persenDiskon).round() : 0;
  final ongkir = jarakKm <= jarakGratisKm
      ? 0
      : (jarakKm - jarakGratisKm).ceil() * ongkirPerKm;
  final total = subtotal - diskon + ongkir;
  final dp = (total / 2).round();

  return RincianBiaya(
    subtotal: subtotal,
    diskon: diskon,
    ongkir: ongkir,
    total: total,
    dp: dp,
    pelunasan: total - dp,
  );
}

const int minimalPorsi = 20;

String? validasiWajib(String? nilai, String namaField) {
  if (nilai == null || nilai.trim().isEmpty) {
    return '$namaField wajib diisi';
  }
  return null;
}

String? validasiPorsi(String? teks) {
  if (teks == null || teks.trim().isEmpty) {
    return 'Jumlah porsi wajib diisi';
  }
  final porsi = int.tryParse(teks.trim());
  if (porsi == null) {
    return 'Jumlah porsi harus angka bulat';
  }
  if (porsi < minimalPorsi) {
    return 'Pesanan minimal $minimalPorsi porsi';
  }
  return null;
}

/// Membaca jarak dari input. Koma diterima sebagai pemisah desimal.
double? bacaJarak(String? teks) {
  if (teks == null) return null;
  final jarak = double.tryParse(teks.trim().replaceAll(',', '.'));
  if (jarak == null || !jarak.isFinite) return null;
  return jarak;
}

String? validasiJarak(String? teks) {
  if (teks == null || teks.trim().isEmpty) {
    return 'Jarak wajib diisi';
  }
  final jarak = bacaJarak(teks);
  if (jarak == null) {
    return 'Jarak harus berupa angka';
  }
  if (jarak < 0) {
    return 'Jarak tidak boleh negatif';
  }
  return null;
}

String? validasiHarga(String? teks) {
  if (teks == null || teks.trim().isEmpty) {
    return 'Harga per porsi wajib diisi';
  }
  final harga = int.tryParse(teks.trim());
  if (harga == null) {
    return 'Harga harus angka bulat';
  }
  if (harga <= 0) {
    return 'Harga harus lebih dari 0';
  }
  return null;
}

const int minimalHariSebelumAcara = 2;

/// Membuang jam, menit, dan detik supaya yang dibandingkan hanya tanggal.
DateTime hanyaTanggal(DateTime waktu) {
  return DateTime(waktu.year, waktu.month, waktu.day);
}

bool tanggalSama(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// [tanggalLama] diisi saat mengedit pesanan. Jika tanggal acara tidak
/// diubah, tanggal tidak divalidasi ulang.
String? validasiTanggalAcara(
  DateTime? tanggal, {
  required DateTime sekarang,
  DateTime? tanggalLama,
}) {
  if (tanggal == null) {
    return 'Tanggal acara wajib dipilih';
  }
  if (tanggalLama != null && tanggalSama(tanggal, tanggalLama)) {
    return null;
  }
  // Jam pada [sekarang] dibuang, jadi palingAwal selalu pukul 00:00.
  final palingAwal = DateTime(
    sekarang.year,
    sekarang.month,
    sekarang.day + minimalHariSebelumAcara,
  );
  if (tanggal.isBefore(palingAwal)) {
    return 'Tanggal acara minimal $minimalHariSebelumAcara hari dari sekarang';
  }
  return null;
}

/// Pesanan hari ini dan mendatang diurutkan dari yang terdekat.
/// Pesanan yang acaranya sudah lewat ditaruh di bawah, terbaru lebih dulu.
List<Pesanan> urutkanPesanan(List<Pesanan> daftar, DateTime sekarang) {
  final hariIni = hanyaTanggal(sekarang);
  final mendatang = <Pesanan>[];
  final lewat = <Pesanan>[];
  for (final pesanan in daftar) {
    if (pesanan.tanggalAcara.isBefore(hariIni)) {
      lewat.add(pesanan);
    } else {
      mendatang.add(pesanan);
    }
  }

  int bandingkanId(Pesanan a, Pesanan b) => (a.id ?? 0).compareTo(b.id ?? 0);

  mendatang.sort((a, b) {
    final hasil = a.tanggalAcara.compareTo(b.tanggalAcara);
    return hasil != 0 ? hasil : bandingkanId(a, b);
  });
  lewat.sort((a, b) {
    final hasil = b.tanggalAcara.compareTo(a.tanggalAcara);
    return hasil != 0 ? hasil : bandingkanId(a, b);
  });
  return [...mendatang, ...lewat];
}

class RekapPorsi {
  /// Kunci: id menu, nilai: jumlah porsi.
  final Map<int, int> porsiPerMenu;
  final int total;

  const RekapPorsi({required this.porsiPerMenu, required this.total});
}

/// Rekap porsi semua pesanan (semua status) pada satu tanggal acara.
RekapPorsi rekapPorsi(List<Pesanan> daftar, DateTime tanggal) {
  final porsiPerMenu = <int, int>{};
  var total = 0;
  for (final pesanan in daftar) {
    if (!tanggalSama(pesanan.tanggalAcara, tanggal)) continue;
    porsiPerMenu[pesanan.menuId] =
        (porsiPerMenu[pesanan.menuId] ?? 0) + pesanan.jumlahPorsi;
    total += pesanan.jumlahPorsi;
  }
  return RekapPorsi(porsiPerMenu: porsiPerMenu, total: total);
}

class RingkasanDashboard {
  /// Selalu berisi kelima status, yang tidak ada pesanannya bernilai 0.
  final Map<StatusPesanan, int> jumlahPerStatus;
  final int totalPesanan;
  final int totalPorsi;

  /// Total biaya pesanan berstatus Selesai.
  final int pendapatanSelesai;

  /// Total biaya pesanan yang belum Selesai.
  final int perkiraanBerjalan;
  final List<Pesanan> pesananTerdekat;

  const RingkasanDashboard({
    required this.jumlahPerStatus,
    required this.totalPesanan,
    required this.totalPorsi,
    required this.pendapatanSelesai,
    required this.perkiraanBerjalan,
    required this.pesananTerdekat,
  });
}

/// Angka ringkasan untuk halaman beranda.
RingkasanDashboard ringkasanDashboard(
  List<Pesanan> daftar,
  DateTime sekarang, {
  int batasTerdekat = 5,
}) {
  final jumlahPerStatus = {
    for (final status in StatusPesanan.values) status: 0,
  };
  var totalPorsi = 0;
  var pendapatanSelesai = 0;
  var perkiraanBerjalan = 0;
  for (final pesanan in daftar) {
    jumlahPerStatus[pesanan.status] = jumlahPerStatus[pesanan.status]! + 1;
    totalPorsi += pesanan.jumlahPorsi;
    final total = hitungBiaya(
      jumlahPorsi: pesanan.jumlahPorsi,
      hargaPerPorsi: pesanan.hargaPerPorsi,
      jarakKm: pesanan.jarakKm,
    ).total;
    if (pesanan.status == StatusPesanan.selesai) {
      pendapatanSelesai += total;
    } else {
      perkiraanBerjalan += total;
    }
  }

  final hariIni = hanyaTanggal(sekarang);
  final terdekat = urutkanPesanan(
    daftar
        .where((p) =>
            p.status != StatusPesanan.selesai &&
            !p.tanggalAcara.isBefore(hariIni))
        .toList(),
    sekarang,
  );

  return RingkasanDashboard(
    jumlahPerStatus: jumlahPerStatus,
    totalPesanan: daftar.length,
    totalPorsi: totalPorsi,
    pendapatanSelesai: pendapatanSelesai,
    perkiraanBerjalan: perkiraanBerjalan,
    pesananTerdekat: terdekat.take(batasTerdekat).toList(),
  );
}

/// Dipakai kalender untuk menandai tanggal yang ada pesanannya.
Map<DateTime, List<Pesanan>> kelompokkanPerTanggal(List<Pesanan> daftar) {
  final hasil = <DateTime, List<Pesanan>>{};
  for (final pesanan in daftar) {
    hasil.putIfAbsent(hanyaTanggal(pesanan.tanggalAcara), () => []).add(pesanan);
  }
  return hasil;
}

/// Harga per porsi yang disimpan ke pesanan. Pesanan baru atau pesanan yang
/// menunya diganti memakai harga menu saat ini; jika menunya tetap, harga
/// lama dipertahankan supaya total pesanan tidak ikut berubah.
int hargaUntukPesanan({required MenuPaket menu, Pesanan? lama}) {
  if (lama != null && lama.menuId == menu.id) {
    return lama.hargaPerPorsi;
  }
  return menu.hargaPerPorsi;
}

/// Posisi pesanan pertama yang acaranya sudah lewat pada daftar hasil
/// [urutkanPesanan], atau -1 jika tidak ada. Dipakai untuk menaruh
/// judul "Acara sudah lewat" di daftar pesanan.
int indeksPesananLewat(List<Pesanan> terurut, DateTime sekarang) {
  final hariIni = hanyaTanggal(sekarang);
  return terurut.indexWhere((p) => p.tanggalAcara.isBefore(hariIni));
}
