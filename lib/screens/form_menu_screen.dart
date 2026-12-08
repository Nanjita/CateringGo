import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/menu_paket.dart';
import '../providers/menu_provider.dart';
import '../services/aturan_pesanan.dart';
import '../services/foto_service.dart';
import '../tema.dart';
import '../widgets/foto_menu.dart';
import '../widgets/tampilan_status.dart';

class FormMenuScreen extends StatefulWidget {
  /// null berarti menambah menu baru.
  final int? menuId;

  const FormMenuScreen({super.key, this.menuId});

  @override
  State<FormMenuScreen> createState() => _FormMenuScreenState();
}

class _FormMenuScreenState extends State<FormMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _isi = TextEditingController();
  final _harga = TextEditingController();

  MenuPaket? _menuLama;
  String? _fotoSementara;
  bool _hapusFoto = false;
  bool _menyimpan = false;

  bool get _modeUbah => widget.menuId != null;

  @override
  void initState() {
    super.initState();
    if (_modeUbah) {
      _menuLama = context.read<MenuProvider>().cari(widget.menuId!);
      final menu = _menuLama;
      if (menu != null) {
        _nama.text = menu.nama;
        _isi.text = menu.isi;
        _harga.text = '${menu.hargaPerPorsi}';
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _isi.dispose();
    _harga.dispose();
    super.dispose();
  }

  /// Foto yang sedang ditampilkan di form (belum tentu sudah tersimpan).
  String? get _fotoTampil {
    if (_fotoSementara != null) return _fotoSementara;
    if (_hapusFoto) return null;
    return _menuLama?.fotoPath;
  }

  Future<void> _pilihFoto(ImageSource sumber) async {
    try {
      final path = await context.read<FotoService>().pilih(sumber);
      if (path == null || !mounted) return;
      setState(() {
        _fotoSementara = path;
        _hapusFoto = false;
      });
    } catch (e) {
      _tampilkanPesan('Foto tidak bisa diambil. Periksa izin aplikasi.');
    }
  }

  void _buangFoto() {
    setState(() {
      _fotoSementara = null;
      _hapusFoto = true;
    });
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    final menu = MenuPaket(
      id: _menuLama?.id,
      nama: _nama.text,
      isi: _isi.text,
      hargaPerPorsi: int.parse(_harga.text.trim()),
      fotoPath: _menuLama?.fotoPath,
    );
    final error = await context.read<MenuProvider>().simpan(
          menu,
          fotoBaruSementara: _fotoSementara,
          hapusFoto: _hapusFoto,
        );

    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (error != null) {
      _tampilkanPesan(error);
      return;
    }
    _tampilkanPesan(_modeUbah ? 'Menu diperbarui' : 'Menu ditambahkan');
    context.pop();
  }

  Future<void> _hapusMenu() async {
    final menu = _menuLama!;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('"${menu.nama}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Warna.merah),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    final alasan = await context.read<MenuProvider>().hapus(menu);
    if (!mounted) return;
    if (alasan != null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Menu tidak bisa dihapus'),
          content: Text(alasan),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
      return;
    }
    _tampilkanPesan('Menu dihapus');
    context.pop();
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    if (_modeUbah && _menuLama == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const TampilanKosong(
          ikon: Icons.search_off,
          judul: 'Menu tidak ditemukan',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Menu' : 'Tambah Menu'),
        actions: [
          if (_modeUbah)
            IconButton(
              tooltip: 'Hapus menu',
              onPressed: _menyimpan ? null : _hapusMenu,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Setelah isian disentuh, pesan error ikut diperbarui saat mengetik.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _BagianFoto(
              path: _fotoTampil,
              onGaleri: () => _pilihFoto(ImageSource.gallery),
              onKamera: () => _pilihFoto(ImageSource.camera),
              onHapus: _fotoTampil == null ? null : _buangFoto,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama menu'),
              validator: (v) => validasiWajib(v, 'Nama menu'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _isi,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Isi paket',
                hintText: 'Contoh: nasi, ayam bakar, sayur asem, sambal',
                alignLabelWithHint: true,
              ),
              validator: (v) => validasiWajib(v, 'Isi paket'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _harga,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga per porsi',
                prefixText: 'Rp ',
              ),
              validator: validasiHarga,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BagianFoto extends StatelessWidget {
  final String? path;
  final VoidCallback onGaleri;
  final VoidCallback onKamera;
  final VoidCallback? onHapus;

  const _BagianFoto({
    required this.path,
    required this.onGaleri,
    required this.onKamera,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, ukuran) => FotoMenu(
            key: ValueKey(path),
            path: path,
            ukuran: 180,
            lebar: ukuran.maxWidth,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onGaleri,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galeri'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onKamera,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Kamera'),
              ),
            ),
            if (onHapus != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Hapus foto',
                onPressed: onHapus,
                icon: const Icon(Icons.delete_outline, color: Warna.merah),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
