import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pesanan.dart';
import '../providers/menu_provider.dart';
import '../providers/pesanan_provider.dart';
import '../services/aturan_pesanan.dart';
import '../tema.dart';
import '../utils/format.dart';
import '../widgets/badge_status.dart';
import '../widgets/kartu_rincian_biaya.dart';
import '../widgets/tampilan_status.dart';

class DetailPesananScreen extends StatelessWidget {
  final int pesananId;

  const DetailPesananScreen({super.key, required this.pesananId});

  @override
  Widget build(BuildContext context) {
    final pesanan = context.watch<PesananProvider>().cari(pesananId);
    if (pesanan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: const TampilanKosong(
          ikon: Icons.search_off,
          judul: 'Pesanan tidak ditemukan',
        ),
      );
    }

    final namaMenu =
        context.watch<MenuProvider>().cari(pesanan.menuId)?.nama ?? '-';
    final rincian = hitungBiaya(
      jumlahPorsi: pesanan.jumlahPorsi,
      hargaPerPorsi: pesanan.hargaPerPorsi,
      jarakKm: pesanan.jarakKm,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        actions: [
          IconButton(
            tooltip: 'Ubah pesanan',
            onPressed: () => context.push('/pesanan/$pesananId/ubah'),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus pesanan',
            onPressed: () => _hapus(context, pesanan),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pesanan.namaPemesan,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      BadgeStatus(status: pesanan.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Info('Tanggal acara', formatTanggalPanjang(pesanan.tanggalAcara)),
                  _Info('Menu', namaMenu),
                  _Info('Harga per porsi', formatRupiah(pesanan.hargaPerPorsi)),
                  _Info('Jumlah porsi', '${pesanan.jumlahPorsi} porsi'),
                  _Info('Jarak', formatJarak(pesanan.jarakKm)),
                  _Info('Dibuat', formatTanggal(pesanan.tanggalDibuat)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          KartuRincianBiaya(rincian: rincian),
          const SizedBox(height: 24),
          const Text(
            'Status pesanan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in StatusPesanan.values)
                ChoiceChip(
                  label: Text(status.label),
                  selected: pesanan.status == status,
                  showCheckmark: false,
                  selectedColor: Warna.utama,
                  labelStyle: TextStyle(
                    color: pesanan.status == status
                        ? Warna.diAtasUtama
                        : Warna.teks,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => _ubahStatus(context, status),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _ubahStatus(BuildContext context, StatusPesanan status) async {
    final error =
        await context.read<PesananProvider>().ubahStatus(pesananId, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? 'Status diubah menjadi ${status.label}')),
      );
  }

  Future<void> _hapus(BuildContext context, Pesanan pesanan) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus pesanan?'),
        content: Text(
          'Pesanan atas nama ${pesanan.namaPemesan} akan dihapus permanen.',
        ),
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
    if (yakin != true || !context.mounted) return;

    final error = await context.read<PesananProvider>().hapus(pesananId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? 'Pesanan dihapus')));
    if (error == null) context.pop();
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String nilai;

  const _Info(this.label, this.nilai);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Warna.teksRedup)),
          ),
          Expanded(
            child: Text(
              nilai,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
