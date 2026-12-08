import 'package:flutter/foundation.dart';

import '../models/menu_paket.dart';
import '../models/pesanan.dart';
import '../services/aturan_pesanan.dart';
import '../services/database_service.dart';
import 'status_muat.dart';

export 'status_muat.dart';

class PesananProvider extends ChangeNotifier {
  final DatabaseService _db;
  final DateTime Function() _jam;

  /// [jam] bisa diganti saat pengujian supaya "sekarang" tetap.
  PesananProvider(this._db, {DateTime Function()? jam})
      : _jam = jam ?? DateTime.now;

  StatusMuat _status = StatusMuat.memuat;
  String? _pesanError;
  List<Pesanan> _semua = [];

  StatusMuat get status => _status;
  String? get pesanError => _pesanError;

  /// Diurutkan dari tanggal acara terdekat; yang sudah lewat di bawah.
  List<Pesanan> get daftar => urutkanPesanan(_semua, _jam());

  /// Posisi judul "Acara sudah lewat" pada [daftar], -1 jika tidak ada.
  int get indeksAcaraLewat => indeksPesananLewat(daftar, _jam());

  Map<DateTime, List<Pesanan>> get perTanggal => kelompokkanPerTanggal(_semua);

  List<Pesanan> pesananPadaTanggal(DateTime tanggal) {
    return daftar.where((p) => tanggalSama(p.tanggalAcara, tanggal)).toList();
  }

  RekapPorsi rekap(DateTime tanggal) => rekapPorsi(_semua, tanggal);

  /// Angka ringkasan untuk halaman beranda.
  RingkasanDashboard get ringkasan => ringkasanDashboard(_semua, _jam());

  Pesanan? cari(int id) {
    for (final pesanan in _semua) {
      if (pesanan.id == id) return pesanan;
    }
    return null;
  }

  Future<void> muat() async {
    _status = StatusMuat.memuat;
    _pesanError = null;
    notifyListeners();
    try {
      _semua = await _db.ambilSemuaPesanan();
      _status = StatusMuat.siap;
    } catch (e) {
      _status = StatusMuat.error;
      _pesanError = 'Gagal memuat daftar pesanan.';
    }
    notifyListeners();
  }

  /// Menyimpan pesanan baru atau hasil edit. Mengembalikan pesan error,
  /// atau null jika berhasil.
  ///
  /// Harga per porsi disalin dari [menu]. Saat edit dengan menu yang sama,
  /// harga lama dipertahankan supaya total pesanan lama tidak berubah.
  Future<String?> simpan(Pesanan pesanan, MenuPaket menu) async {
    final lama = pesanan.id == null ? null : cari(pesanan.id!);

    final pesanValidasi = validasiWajib(pesanan.namaPemesan, 'Nama pemesan') ??
        validasiTanggalAcara(
          pesanan.tanggalAcara,
          sekarang: _jam(),
          tanggalLama: lama?.tanggalAcara,
        ) ??
        validasiPorsi('${pesanan.jumlahPorsi}') ??
        validasiJarak('${pesanan.jarakKm}');
    if (pesanValidasi != null) return pesanValidasi;

    final data = pesanan.copyWith(
      namaPemesan: pesanan.namaPemesan.trim(),
      menuId: menu.id,
      hargaPerPorsi: hargaUntukPesanan(menu: menu, lama: lama),
      status: lama?.status ?? StatusPesanan.baru,
      tanggalDibuat: lama?.tanggalDibuat ?? _jam(),
    );

    try {
      if (lama == null) {
        await _db.tambahPesanan(data);
      } else {
        await _db.ubahPesanan(data);
      }
    } catch (e) {
      return 'Gagal menyimpan pesanan. Coba lagi.';
    }
    await _segarkan();
    return null;
  }

  Future<String?> ubahStatus(int id, StatusPesanan status) async {
    try {
      await _db.ubahStatusPesanan(id, status);
    } catch (e) {
      return 'Gagal mengubah status. Coba lagi.';
    }
    await _segarkan();
    return null;
  }

  Future<String?> hapus(int id) async {
    try {
      await _db.hapusPesanan(id);
    } catch (e) {
      return 'Gagal menghapus pesanan. Coba lagi.';
    }
    await _segarkan();
    return null;
  }

  /// Memuat ulang data tanpa menampilkan status memuat.
  Future<void> _segarkan() async {
    try {
      _semua = await _db.ambilSemuaPesanan();
      _status = StatusMuat.siap;
      _pesanError = null;
    } catch (e) {
      _status = StatusMuat.error;
      _pesanError = 'Gagal memuat daftar pesanan.';
    }
    notifyListeners();
  }
}
