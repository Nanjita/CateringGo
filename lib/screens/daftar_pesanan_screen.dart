import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../providers/pesanan_provider.dart';
import '../tema.dart';
import '../widgets/kartu_pesanan.dart';
import '../widgets/tampilan_status.dart';

class DaftarPesananScreen extends StatelessWidget {
  const DaftarPesananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pesananProvider = context.watch<PesananProvider>();
    final menuProvider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah pesanan',
        onPressed: () => context.push('/pesanan/tambah'),
        child: const Icon(Icons.add),
      ),
      body: PenjagaMuat(
        status: [pesananProvider.status, menuProvider.status],
        pesanError: pesananProvider.pesanError ??
            menuProvider.pesanError ??
            'Gagal memuat data.',
        onCobaLagi: () {
          pesananProvider.muat();
          menuProvider.muat();
        },
        builder: (context) {
          final daftar = pesananProvider.daftar;
          if (daftar.isEmpty) {
            return TampilanKosong(
              ikon: Icons.receipt_long_outlined,
              judul: 'Belum ada pesanan',
              keterangan: 'Pesanan acara yang masuk akan tampil di sini.',
              labelAksi: 'Tambah pesanan',
              onAksi: () => context.push('/pesanan/tambah'),
            );
          }

          final indeksLewat = pesananProvider.indeksAcaraLewat;

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final pesanan = daftar[index];
              final kartu = Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KartuPesanan(
                  pesanan: pesanan,
                  namaMenu:
                      menuProvider.cari(pesanan.menuId)?.nama ?? 'Menu dihapus',
                  onTap: () => context.push('/pesanan/${pesanan.id}'),
                ),
              );
              if (index != indeksLewat) return kartu;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(4, 8, 4, 12),
                    child: Text(
                      'Acara sudah lewat',
                      style: TextStyle(
                        color: Warna.teksRedup,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  kartu,
                ],
              );
            },
          );
        },
      ),
    );
  }
}
