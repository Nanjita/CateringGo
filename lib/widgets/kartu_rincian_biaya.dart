import 'package:material_ui/material_ui.dart';

import '../services/aturan_pesanan.dart';
import '../tema.dart';
import '../utils/format.dart';

class KartuRincianBiaya extends StatelessWidget {
  final RincianBiaya rincian;

  const KartuRincianBiaya({super.key, required this.rincian});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Rincian biaya',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _Baris('Subtotal', formatRupiah(rincian.subtotal)),
            _Baris(
              'Diskon',
              rincian.diskon == 0 ? '-' : '-${formatRupiah(rincian.diskon)}',
            ),
            _Baris(
              'Ongkir',
              rincian.ongkir == 0 ? 'Gratis' : formatRupiah(rincian.ongkir),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(),
            ),
            _Baris('Total', formatRupiah(rincian.total), tebal: true),
            const SizedBox(height: 4),
            _Baris('DP (50%)', formatRupiah(rincian.dp)),
            _Baris('Pelunasan', formatRupiah(rincian.pelunasan)),
          ],
        ),
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  final String label;
  final String nilai;
  final bool tebal;

  const _Baris(this.label, this.nilai, {this.tebal = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: tebal ? Warna.teks : Warna.teksRedup,
                fontWeight: tebal ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontSize: tebal ? 18 : 14,
              fontWeight: tebal ? FontWeight.w700 : FontWeight.w500,
              color: tebal ? Warna.utama : Warna.teks,
            ),
          ),
        ],
      ),
    );
  }
}
