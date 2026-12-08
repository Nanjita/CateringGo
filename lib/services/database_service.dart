import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/menu_paket.dart';
import '../models/pesanan.dart';

class DatabaseService {
  static const _namaFile = 'katering.db';
  static const _versi = 1;

  final DatabaseFactory _factory;
  final String? _path;
  Database? _db;

  /// [factory] dan [path] bisa diganti saat pengujian.
  DatabaseService({DatabaseFactory? factory, this._path})
      : _factory = factory ?? databaseFactory;

  Future<Database> get _database async {
    final db = _db;
    if (db != null) return db;

    final path = _path ?? p.join(await _factory.getDatabasesPath(), _namaFile);
    final dibuka = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _versi,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _buatTabel,
      ),
    );
    _db = dibuka;
    return dibuka;
  }

  Future<void> _buatTabel(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE menu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        isi TEXT NOT NULL,
        harga_per_porsi INTEGER NOT NULL,
        foto_path TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pemesan TEXT NOT NULL,
        tanggal_acara TEXT NOT NULL,
        menu_id INTEGER NOT NULL REFERENCES menu(id) ON DELETE RESTRICT,
        harga_per_porsi INTEGER NOT NULL,
        jumlah_porsi INTEGER NOT NULL,
        jarak_km REAL NOT NULL,
        status TEXT NOT NULL,
        tanggal_dibuat TEXT NOT NULL
      )
    ''');
  }

  Future<void> tutup() async {
    await _db?.close();
    _db = null;
  }

  // ---------- Menu ----------

  Future<List<MenuPaket>> ambilSemuaMenu() async {
    final db = await _database;
    final hasil = await db.query('menu', orderBy: 'nama COLLATE NOCASE');
    return hasil.map(MenuPaket.fromMap).toList();
  }

  Future<MenuPaket> tambahMenu(MenuPaket menu) async {
    final db = await _database;
    final id = await db.insert('menu', menu.toMap()..remove('id'));
    return menu.copyWith(id: id);
  }

  Future<void> ubahMenu(MenuPaket menu) async {
    final db = await _database;
    await db.update('menu', menu.toMap(), where: 'id = ?', whereArgs: [menu.id]);
  }

  Future<void> hapusMenu(int id) async {
    final db = await _database;
    await db.delete('menu', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> jumlahPesananPakaiMenu(int menuId) async {
    final db = await _database;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM pesanan WHERE menu_id = ?',
      [menuId],
    );
    return hasil.first['jumlah'] as int;
  }

  // ---------- Pesanan ----------

  Future<List<Pesanan>> ambilSemuaPesanan() async {
    final db = await _database;
    final hasil = await db.query('pesanan', orderBy: 'tanggal_acara, id');
    return hasil.map(Pesanan.fromMap).toList();
  }

  Future<Pesanan> tambahPesanan(Pesanan pesanan) async {
    final db = await _database;
    final id = await db.insert('pesanan', pesanan.toMap()..remove('id'));
    return pesanan.copyWith(id: id);
  }

  Future<void> ubahPesanan(Pesanan pesanan) async {
    final db = await _database;
    await db.update(
      'pesanan',
      pesanan.toMap(),
      where: 'id = ?',
      whereArgs: [pesanan.id],
    );
  }

  Future<void> ubahStatusPesanan(int id, StatusPesanan status) async {
    final db = await _database;
    await db.update(
      'pesanan',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> hapusPesanan(int id) async {
    final db = await _database;
    await db.delete('pesanan', where: 'id = ?', whereArgs: [id]);
  }
}
