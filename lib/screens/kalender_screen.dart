import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/pesanan.dart';
import '../providers/menu_provider.dart';
import '../providers/pesanan_provider.dart';
import '../services/aturan_pesanan.dart';
import '../tema.dart';
import '../utils/format.dart';
import '../widgets/kartu_pesanan.dart';
import '../widgets/tampilan_status.dart';

class KalenderScreen extends StatefulWidget {
  const KalenderScreen({super.key});

  @override
  State<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends State<KalenderScreen> {
  DateTime _bulanTampil = hanyaTanggal(DateTime.now());
  DateTime _terpilih = hanyaTanggal(DateTime.now());

  void _gantiBulan(int geser) {
    setState(() {
      _bulanTampil = DateTime(_bulanTampil.year, _bulanTampil.month + geser, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pesananProvider = context.watch<PesananProvider>();
    final menuProvider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kalender')),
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
          final perTanggal = pesananProvider.perTanggal;
          final pesananHariIni = pesananProvider.pesananPadaTanggal(_terpilih);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                  child: Column(
                    children: [
                      _HeaderBulan(
                        bulan: _bulanTampil,
                        onSebelumnya: () => _gantiBulan(-1),
                        onBerikutnya: () => _gantiBulan(1),
                      ),
                      _kalender(perTanggal),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                formatTanggalPanjang(_terpilih),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (pesananHariIni.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Tidak ada pesanan pada tanggal ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Warna.teksRedup),
                  ),
                )
              else
                for (final pesanan in pesananHariIni)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: KartuPesanan(
                      pesanan: pesanan,
                      namaMenu: menuProvider.cari(pesanan.menuId)?.nama ?? '-',
                      onTap: () => context.push('/pesanan/${pesanan.id}'),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _kalender(Map<DateTime, List<Pesanan>> perTanggal) {
    const teks = TextStyle(color: Warna.teks);
    return TableCalendar<Pesanan>(
      locale: 'id_ID',
      firstDay: DateTime(2020),
      lastDay: DateTime(2100, 12, 31),
      focusedDay: _bulanTampil,
      headerVisible: false,
      startingDayOfWeek: StartingDayOfWeek.monday,
      availableGestures: AvailableGestures.horizontalSwipe,
      selectedDayPredicate: (hari) => isSameDay(hari, _terpilih),
      eventLoader: (hari) => perTanggal[hanyaTanggal(hari)] ?? const [],
      onDaySelected: (dipilih, fokus) {
        setState(() {
          _terpilih = hanyaTanggal(dipilih);
          _bulanTampil = hanyaTanggal(fokus);
        });
      },
      onPageChanged: (fokus) {
        setState(() => _bulanTampil = hanyaTanggal(fokus));
      },
      calendarBuilders: CalendarBuilders(
        // Titik penanda: putih di tanggal terpilih supaya tidak menyatu
        // dengan lingkaran hijau.
        markerBuilder: (context, hari, daftar) {
          if (daftar.isEmpty) return null;
          return Positioned(
            bottom: 2,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSameDay(hari, _terpilih) ? Warna.teks : Warna.utama,
              ),
            ),
          );
        },
      ),
      daysOfWeekStyle: const DaysOfWeekStyle(
        weekdayStyle: TextStyle(color: Warna.teksRedup, fontSize: 12),
        weekendStyle: TextStyle(color: Warna.teksRedup, fontSize: 12),
      ),
      calendarStyle: const CalendarStyle(
        // Lingkaran dibuat lebih kecil supaya titik penanda tetap terlihat.
        cellMargin: EdgeInsets.all(9),
        defaultTextStyle: teks,
        weekendTextStyle: teks,
        outsideTextStyle: TextStyle(color: Color(0xFFB5B9C0)),
        todayDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.fromBorderSide(BorderSide(color: Warna.utama)),
        ),
        todayTextStyle: TextStyle(color: Warna.utama, fontWeight: FontWeight.w600),
        selectedDecoration: BoxDecoration(
          color: Warna.utama,
          shape: BoxShape.circle,
        ),
        selectedTextStyle: TextStyle(
          color: Warna.diAtasUtama,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HeaderBulan extends StatelessWidget {
  final DateTime bulan;
  final VoidCallback onSebelumnya;
  final VoidCallback onBerikutnya;

  const _HeaderBulan({
    required this.bulan,
    required this.onSebelumnya,
    required this.onBerikutnya,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Bulan sebelumnya',
          onPressed: onSebelumnya,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            DateFormat('MMMM yyyy', 'id_ID').format(bulan),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: 'Bulan berikutnya',
          onPressed: onBerikutnya,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
