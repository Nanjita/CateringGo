import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FotoService {
  final Future<Directory> Function() _direktoriDokumen;
  final ImagePicker _picker;
  int _urutan = 0;

  /// [direktoriDokumen] bisa diganti saat pengujian.
  FotoService({
    Future<Directory> Function()? direktoriDokumen,
    ImagePicker? picker,
  })  : _direktoriDokumen =
            direktoriDokumen ?? getApplicationDocumentsDirectory,
        _picker = picker ?? ImagePicker();

  /// Mengembalikan path file sementara (cache), atau null jika dibatalkan.
  /// Path ini belum boleh disimpan; salin dulu dengan [salinKeDokumen].
  Future<String?> pilih(ImageSource sumber) async {
    final file = await _picker.pickImage(
      source: sumber,
      maxWidth: 1280,
      imageQuality: 80,
    );
    return file?.path;
  }

  /// Menyalin foto ke folder foto_menu di direktori dokumen aplikasi.
  Future<String> salinKeDokumen(String pathSementara) async {
    final dokumen = await _direktoriDokumen();
    final folder = Directory(p.join(dokumen.path, 'foto_menu'));
    await folder.create(recursive: true);

    _urutan++;
    final nama = 'menu_${DateTime.now().millisecondsSinceEpoch}_$_urutan'
        '${p.extension(pathSementara)}';
    final hasil = await File(pathSementara).copy(p.join(folder.path, nama));
    return hasil.path;
  }

  Future<void> hapus(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  bool ada(String? path) {
    if (path == null) return false;
    return File(path).existsSync();
  }
}
