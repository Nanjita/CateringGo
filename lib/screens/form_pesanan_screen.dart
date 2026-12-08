import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/menu_paket.dart';
import '../models/pesanan.dart';
import '../providers/menu_provider.dart';
import '../providers/pesanan_provider.dart';
import '../services/aturan_pesanan.dart';
import '../utils/format.dart';
import '../widgets/kartu_rincian_biaya.dart';
import '../widgets/tampilan_status.dart';

class FormPesananScreen extends StatefulWidget {
  /// null berarti menambah pesanan baru.
  final int? pesananId;

  const FormPesananScreen({super.key, this.pesananId});

  @override
  State<FormPesananScreen> createState() => _FormPesananScreenState();
}

class _FormPesananScreenState extends State<FormPesananScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _tanggalTeks = TextEditingController();
  final _porsi = TextEditingController();
  final _jarak = TextEditingController();

  Pesanan? _lama;
  DateTime? _tanggalAcara;
  int? _menuId;
  bool _menyimpan = false;

  bool get _modeUbah => widget.pesananId != null;

  @override
  void initState() {
    super.initState();
    if (_modeUbah) {
      _lama = context.read<PesananProvider>().cari(widget.pesananId!);
      final lama = _lama;
      if (lama != null) {
        _nama.text = lama.namaPemesan;
        _porsi.text = '${lama.jumlahPorsi}';
        _jarak.text = teksJarakInput(lama.jarakKm);
        _menuId = lama.menuId;
        _aturTanggal(lama.tanggalAcara);
      }
    }
    // Rincian biaya dihitung ulang setiap kali porsi atau jarak diketik.
    _porsi.addListener(_segarkan);
    _jarak.addListener(_segarkan);
  }

  @override
  void dispose() {
    _nama.dispose();
    _tanggalTeks.dispose();
    _porsi.dispose();
    _jarak.dispose();
    super.dispose();
  }

  void _segarkan() => setState(() {});

  void _aturTanggal(DateTime tanggal) {
    _tanggalAcara = tanggal;
    _tanggalTeks.text = formatTanggalPanjang(tanggal);
  }

  Future<void> _pilihTanggal() async {
    final hariIni = hanyaTanggal(DateTime.now());
    final tanggalLama = _lama?.tanggalAcara;
    final awal = tanggalLama != null && tanggalLama.isBefore(hariIni)
        ? tanggalLama
        : hariIni;
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggalAcara ?? hariIni.add(const Duration(days: 2)),
      firstDate: awal,
      lastDate: DateTime(hariIni.year + 3, 12, 31),
      helpText: 'Pilih tanggal acara',
    );
    if (dipilih == null) return;
    setState(() => _aturTanggal(dipilih));
    _formKey.currentState?.validate();
  }

  MenuPaket? _menuTerpilih(List<MenuPaket> daftarMenu) {
    for (final menu in daftarMenu) {
      if (menu.id == _menuId) return menu;
    }
    return null;
  }

  RincianBiaya _rincian(MenuPaket? menu) {
    return hitungBiaya(
      jumlahPorsi: int.tryParse(_porsi.text.trim()) ?? 0,
      hargaPerPorsi: menu == null ? 0 : hargaUntukPesanan(menu: menu, lama: _lama),
      jarakKm: bacaJarak(_jarak.text) ?? 0,
    );
  }

  Future<void> _simpan(MenuPaket? menu) async {
    if (!_formKey.currentState!.validate() || menu == null) return;
    setState(() => _menyimpan = true);

    final pesanan = Pesanan(
      id: _lama?.id,
      namaPemesan: _nama.text,
      tanggalAcara: _tanggalAcara!,
      menuId: menu.id!,
      hargaPerPorsi: menu.hargaPerPorsi,
      jumlahPorsi: int.parse(_porsi.text.trim()),
      jarakKm: bacaJarak(_jarak.text)!,
      tanggalDibuat: _lama?.tanggalDibuat ?? DateTime.now(),
    );
    final error = await context.read<PesananProvider>().simpan(pesanan, menu);

    if (!mounted) return;
    setState(() => _menyimpan = false);
    final pesan = error ?? (_modeUbah ? 'Pesanan diperbarui' : 'Pesanan ditambahkan');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
    if (error == null) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = context.watch<MenuProvider>();
    final judul = _modeUbah ? 'Ubah Pesanan' : 'Tambah Pesanan';

    if (_modeUbah && _lama == null) {
      return Scaffold(
        appBar: AppBar(title: Text(judul)),
        body: const TampilanKosong(
          ikon: Icons.search_off,
          judul: 'Pesanan tidak ditemukan',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: PenjagaMuat(
        status: [menuProvider.status],
        pesanError: menuProvider.pesanError ?? 'Gagal memuat daftar menu.',
        onCobaLagi: menuProvider.muat,
        builder: (context) {
          final daftarMenu = menuProvider.daftar;
          if (daftarMenu.isEmpty) {
            return TampilanKosong(
              ikon: Icons.restaurant_menu,
              judul: 'Belum ada menu',
              keterangan: 'Tambahkan menu dulu sebelum membuat pesanan.',
              labelAksi: 'Tambah menu',
              onAksi: () => context.push('/menu/tambah'),
            );
          }
          final menu = _menuTerpilih(daftarMenu);
          return _isiForm(daftarMenu, menu);
        },
      ),
    );
  }

  Widget _isiForm(List<MenuPaket> daftarMenu, MenuPaket? menu) {
    return Form(
      key: _formKey,
      // Setelah isian disentuh, pesan error ikut diperbarui saat mengetik.
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nama pemesan'),
            validator: (v) => validasiWajib(v, 'Nama pemesan'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _tanggalTeks,
            readOnly: true,
            onTap: _pilihTanggal,
            decoration: const InputDecoration(
              labelText: 'Tanggal acara',
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
            validator: (_) => validasiTanggalAcara(
              _tanggalAcara,
              sekarang: DateTime.now(),
              tanggalLama: _lama?.tanggalAcara,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: menu?.id,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Menu'),
            items: [
              for (final m in daftarMenu)
                DropdownMenuItem(
                  value: m.id,
                  // Saat edit, menu yang sama menampilkan harga lama yang
                  // memang dipakai pesanan ini.
                  child: Text(
                    '${m.nama} · '
                    '${formatRupiah(hargaUntukPesanan(menu: m, lama: _lama))}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _menuId = id),
            validator: (id) => id == null ? 'Menu wajib dipilih' : null,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _porsi,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah porsi',
                    suffixText: 'porsi',
                  ),
                  validator: validasiPorsi,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _jarak,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Jarak',
                    suffixText: 'km',
                  ),
                  validator: validasiJarak,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          KartuRincianBiaya(rincian: _rincian(menu)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _menyimpan ? null : () => _simpan(menu),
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
    );
  }
}
