import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pesanan.dart';
import '../providers/menu_provider.dart';
import '../providers/pesanan_provider.dart';
import '../tema.dart';
import '../utils/format.dart';
import '../widgets/badge_status.dart';
import '../widgets/kartu_pesanan.dart';
import '../widgets/tampilan_status.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pesananProvider = context.watch<PesananProvider>();
    final menuProvider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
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
          final ringkasan = pesananProvider.ringkasan;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _KartuPendapatan(
                pendapatan: ringkasan.pendapatanSelesai,
                perkiraan: ringkasan.perkiraanBerjalan,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KartuAngka(
                      label: 'Total pesanan',
                      nilai: '${ringkasan.totalPesanan}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuAngka(
                      label: 'Total porsi',
                      nilai: '${ringkasan.totalPorsi}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _JudulBagian('Status pesanan'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      for (final status in StatusPesanan.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              BadgeStatus(status: status),
                              const Spacer(),
                              Text(
                                '${ringkasan.jumlahPerStatus[status]}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _JudulBagian('Acara hari ini / terdekat'),
              if (ringkasan.pesananTerdekat.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada acara mendatang.',
                      style: TextStyle(color: Warna.teksRedup),
                    ),
                  ),
                )
              else
                for (final pesanan in ringkasan.pesananTerdekat)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: KartuPesanan(
                      pesanan: pesanan,
                      namaMenu:
                          menuProvider.cari(pesanan.menuId)?.nama ?? 'Menu dihapus',
                      onTap: () => context.push('/pesanan/${pesanan.id}'),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  final String teks;

  const _JudulBagian(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _KartuPendapatan extends StatelessWidget {
  final int pendapatan;
  final int perkiraan;

  const _KartuPendapatan({required this.pendapatan, required this.perkiraan});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pendapatan (pesanan selesai)',
              style: TextStyle(color: Warna.teksRedup, fontSize: 13),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatRupiah(pendapatan),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Warna.utama,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Perkiraan belum selesai',
                    style: TextStyle(color: Warna.teksRedup),
                  ),
                ),
                Text(
                  formatRupiah(perkiraan),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuAngka extends StatelessWidget {
  final String label;
  final String nilai;

  const _KartuAngka({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Warna.teksRedup, fontSize: 13),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                nilai,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
