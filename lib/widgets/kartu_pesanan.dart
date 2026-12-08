import 'package:material_ui/material_ui.dart';

import '../models/pesanan.dart';
import '../services/aturan_pesanan.dart';
import '../tema.dart';
import '../utils/format.dart';
import 'badge_status.dart';

class KartuPesanan extends StatelessWidget {
  final Pesanan pesanan;
  final String namaMenu;
  final VoidCallback onTap;

  const KartuPesanan({
    super.key,
    required this.pesanan,
    required this.namaMenu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final rincian = hitungBiaya(
      jumlahPorsi: pesanan.jumlahPorsi,
      hargaPerPorsi: pesanan.hargaPerPorsi,
      jarakKm: pesanan.jarakKm,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BadgeStatus(status: pesanan.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${formatTanggal(pesanan.tanggalAcara)} · $namaMenu',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Warna.teksRedup),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    '${pesanan.jumlahPorsi} porsi',
                    style: const TextStyle(color: Warna.teksRedup),
                  ),
                  const Spacer(),
                  Text(
                    formatRupiah(rincian.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Warna.utama,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
