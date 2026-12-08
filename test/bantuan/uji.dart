// Kelas bantuan untuk test provider (bukan file test).
import 'package:pesanan_katering/models/menu_paket.dart';
import 'package:pesanan_katering/models/pesanan.dart';
import 'package:pesanan_katering/services/database_service.dart';
import 'package:pesanan_katering/services/foto_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Database SQLite in-memory yang bisa dibuat gagal untuk menguji
/// tampilan error.
class DatabaseUji extends DatabaseService {
  bool gagalMuat = false;
  bool gagalSimpan = false;

  DatabaseUji() : super(factory: databaseFactoryFfi, path: inMemoryDatabasePath);

  @override
  Future<List<MenuPaket>> ambilSemuaMenu() {
    if (gagalMuat) throw Exception('database rusak');
    return super.ambilSemuaMenu();
  }

  @override
  Future<List<Pesanan>> ambilSemuaPesanan() {
    if (gagalMuat) throw Exception('database rusak');
    return super.ambilSemuaPesanan();
  }

  @override
  Future<MenuPaket> tambahMenu(MenuPaket menu) {
    if (gagalSimpan) throw Exception('gagal simpan');
    return super.tambahMenu(menu);
  }

  @override
  Future<void> ubahMenu(MenuPaket menu) {
    if (gagalSimpan) throw Exception('gagal simpan');
    return super.ubahMenu(menu);
  }

  @override
  Future<Pesanan> tambahPesanan(Pesanan pesanan) {
    if (gagalSimpan) throw Exception('gagal simpan');
    return super.tambahPesanan(pesanan);
  }

  @override
  Future<void> ubahPesanan(Pesanan pesanan) {
    if (gagalSimpan) throw Exception('gagal simpan');
    return super.ubahPesanan(pesanan);
  }
}

/// Foto service palsu: tidak menyentuh file, hanya mencatat panggilan.
class FotoUji extends FotoService {
  final List<String> disalin = [];
  final List<String> dihapus = [];

  @override
  Future<String> salinKeDokumen(String pathSementara) async {
    final hasil = '/dokumen/foto_menu/salinan_${disalin.length + 1}.jpg';
    disalin.add(hasil);
    return hasil;
  }

  @override
  Future<void> hapus(String? path) async {
    if (path != null) dihapus.add(path);
  }

  @override
  bool ada(String? path) => path != null;
}
