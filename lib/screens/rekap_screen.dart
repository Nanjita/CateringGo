import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../providers/pesanan_provider.dart';
import '../services/aturan_pesanan.dart';
import '../tema.dart';
import '../utils/format.dart';
import '../widgets/tampilan_status.dart';

class RekapScreen extends StatefulWidget {
  const RekapScreen({super.key});

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  DateTime _tanggal = hanyaTanggal(DateTime.now());

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 3, 12, 31),
      helpText: 'Pilih tanggal rekap',
    );
    if (dipilih != null) setState(() => _tanggal = dipilih);
  }

  @override
  Widget build(BuildContext context) {
    final pesananProvider = context.watch<PesananProvider>();
    final menuProvider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Porsi')),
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
          final rekap = pesananProvider.rekap(_tanggal);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: _pilihTanggal,
                  leading: const Icon(Icons.event, color: Warna.utama),
                  title: const Text(
                    'Tanggal acara',
                    style: TextStyle(color: Warna.teksRedup, fontSize: 13),
                  ),
                  subtitle: Text(
                    formatTanggalPanjang(_tanggal),
                    style: const TextStyle(
                      color: Warna.teks,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                ),
              ),
              const SizedBox(height: 20),
              if (rekap.porsiPerMenu.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: TampilanKosong(
                    ikon: Icons.inventory_2_outlined,
                    judul: 'Tidak ada pesanan',
                    keterangan: 'Belum ada pesanan untuk tanggal ini.',
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Porsi per menu',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final entri in rekap.porsiPerMenu.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    menuProvider.cari(entri.key)?.nama ?? '-',
                                  ),
                                ),
                                Text(
                                  '${entri.value} porsi',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(),
                        ),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Total keseluruhan',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              '${rekap.total} porsi',
                              style: const TextStyle(
                                fontSize: 18,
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
            ],
          );
        },
      ),
    );
  }
}
