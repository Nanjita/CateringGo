import 'package:flutter/foundation.dart';

import '../models/menu_paket.dart';
import '../services/aturan_pesanan.dart';
import '../services/database_service.dart';
import '../services/foto_service.dart';
import 'status_muat.dart';

export 'status_muat.dart';

class MenuProvider extends ChangeNotifier {
  final DatabaseService _db;
  final FotoService _foto;

  MenuProvider(this._db, this._foto);

  StatusMuat _status = StatusMuat.memuat;
  String? _pesanError;
  List<MenuPaket> _daftar = [];

  StatusMuat get status => _status;
  String? get pesanError => _pesanError;
  List<MenuPaket> get daftar => List.unmodifiable(_daftar);

  MenuPaket? cari(int id) {
    for (final menu in _daftar) {
      if (menu.id == id) return menu;
    }
    return null;
  }

  Future<void> muat() async {
    _status = StatusMuat.memuat;
    _pesanError = null;
    notifyListeners();
    try {
      _daftar = await _db.ambilSemuaMenu();
      _status = StatusMuat.siap;
    } catch (e) {
      _status = StatusMuat.error;
      _pesanError = 'Gagal memuat daftar menu.';
    }
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  ///
  /// [fotoBaruSementara] adalah path dari image picker (cache). Foto lama
  /// baru dihapus setelah data berhasil disimpan, supaya batal/gagal simpan
  /// tidak menghilangkan foto.
  Future<String?> simpan(
    MenuPaket menu, {
    String? fotoBaruSementara,
    bool hapusFoto = false,
  }) async {
    final pesanValidasi = validasiWajib(menu.nama, 'Nama menu') ??
        validasiWajib(menu.isi, 'Isi paket') ??
        validasiHarga('${menu.hargaPerPorsi}');
    if (pesanValidasi != null) return pesanValidasi;

    final fotoLama = menu.id == null ? null : cari(menu.id!)?.fotoPath;
    String? fotoBaru;
    var data = menu.copyWith(nama: menu.nama.trim(), isi: menu.isi.trim());

    try {
      if (fotoBaruSementara != null) {
        fotoBaru = await _foto.salinKeDokumen(fotoBaruSementara);
        data = data.copyWith(fotoPath: fotoBaru);
      } else if (hapusFoto) {
        data = data.copyWith(tanpaFoto: true);
      }

      if (data.id == null) {
        data = await _db.tambahMenu(data);
      } else {
        await _db.ubahMenu(data);
      }
    } catch (e) {
      if (fotoBaru != null) await _hapusFotoDiam(fotoBaru);
      return 'Gagal menyimpan menu. Coba lagi.';
    }

    if (fotoLama != null && fotoLama != data.fotoPath) {
      await _hapusFotoDiam(fotoLama);
    }
    await _segarkan();
    return null;
  }

  /// Mengembalikan alasan jika menu tidak bisa dihapus, atau null jika berhasil.
  Future<String?> hapus(MenuPaket menu) async {
    try {
      final jumlah = await _db.jumlahPesananPakaiMenu(menu.id!);
      if (jumlah > 0) {
        return 'Menu tidak bisa dihapus karena masih dipakai $jumlah pesanan.';
      }
      await _db.hapusMenu(menu.id!);
    } catch (e) {
      return 'Gagal menghapus menu. Coba lagi.';
    }
    await _hapusFotoDiam(menu.fotoPath);
    await _segarkan();
    return null;
  }

  /// Memuat ulang daftar tanpa menampilkan status memuat.
  Future<void> _segarkan() async {
    try {
      _daftar = await _db.ambilSemuaMenu();
      _status = StatusMuat.siap;
      _pesanError = null;
    } catch (e) {
      _status = StatusMuat.error;
      _pesanError = 'Gagal memuat daftar menu.';
    }
    notifyListeners();
  }

  /// Gagal menghapus file foto tidak boleh menggagalkan penyimpanan data.
  Future<void> _hapusFotoDiam(String? path) async {
    try {
      await _foto.hapus(path);
    } catch (_) {}
  }
}
