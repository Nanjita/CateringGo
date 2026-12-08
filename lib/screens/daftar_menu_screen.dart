import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/menu_paket.dart';
import '../providers/menu_provider.dart';
import '../tema.dart';
import '../utils/format.dart';
import '../widgets/foto_menu.dart';
import '../widgets/tampilan_status.dart';

class DaftarMenuScreen extends StatelessWidget {
  const DaftarMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah menu',
        onPressed: () => context.push('/menu/tambah'),
        child: const Icon(Icons.add),
      ),
      body: PenjagaMuat(
        status: [provider.status],
        pesanError: provider.pesanError ?? 'Gagal memuat daftar menu.',
        onCobaLagi: provider.muat,
        builder: (context) {
          if (provider.daftar.isEmpty) {
            return TampilanKosong(
              ikon: Icons.restaurant_menu,
              judul: 'Belum ada menu',
              keterangan: 'Tambahkan paket menu yang dijual.',
              labelAksi: 'Tambah menu',
              onAksi: () => context.push('/menu/tambah'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: provider.daftar.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final menu = provider.daftar[index];
              return _KartuMenu(
                menu: menu,
                onTap: () => context.push('/menu/${menu.id}/ubah'),
              );
            },
          );
        },
      ),
    );
  }
}

class _KartuMenu extends StatelessWidget {
  final MenuPaket menu;
  final VoidCallback onTap;

  const _KartuMenu({required this.menu, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FotoMenu(path: menu.fotoPath, ukuran: 84),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menu.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      menu.isi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Warna.teksRedup),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${formatRupiah(menu.hargaPerPorsi)} / porsi',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Warna.utama,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
