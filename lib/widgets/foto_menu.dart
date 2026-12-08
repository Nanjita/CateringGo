import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Menampilkan foto menu. Jika path kosong atau file sudah tidak ada,
/// yang tampil adalah placeholder ikon.
class FotoMenu extends StatelessWidget {
  final String? path;
  final double ukuran;
  final double? lebar;

  const FotoMenu({super.key, this.path, this.ukuran = 64, this.lebar});

  @override
  Widget build(BuildContext context) {
    final file = path == null ? null : File(path!);
    final ada = file != null && file.existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: lebar ?? ukuran,
        height: ukuran,
        child: ada
            ? Image.file(
                file,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _Placeholder(),
              )
            : const _Placeholder(),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Warna.garis,
      child: Center(
        child: Icon(Icons.restaurant, color: Warna.teksRedup),
      ),
    );
  }
}
