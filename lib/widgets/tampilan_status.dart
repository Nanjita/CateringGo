import 'package:material_ui/material_ui.dart';

import '../providers/status_muat.dart';
import '../tema.dart';

class TampilanMemuat extends StatelessWidget {
  const TampilanMemuat({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class TampilanKosong extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String? keterangan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  const TampilanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    this.keterangan,
    this.labelAksi,
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 48, color: Warna.teksRedup),
            const SizedBox(height: 16),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (keterangan != null) ...[
              const SizedBox(height: 8),
              Text(
                keterangan!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Warna.teksRedup),
              ),
            ],
            if (labelAksi != null && onAksi != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: onAksi,
                icon: const Icon(Icons.add),
                label: Text(labelAksi!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TampilanError extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;

  const TampilanError({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Warna.merah),
            const SizedBox(height: 16),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menampilkan memuat / error sesuai status data, dan [builder] jika siap.
class PenjagaMuat extends StatelessWidget {
  final List<StatusMuat> status;
  final String pesanError;
  final VoidCallback onCobaLagi;
  final WidgetBuilder builder;

  const PenjagaMuat({
    super.key,
    required this.status,
    required this.pesanError,
    required this.onCobaLagi,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    if (status.contains(StatusMuat.error)) {
      return TampilanError(pesan: pesanError, onCobaLagi: onCobaLagi);
    }
    if (status.contains(StatusMuat.memuat)) {
      return const TampilanMemuat();
    }
    return builder(context);
  }
}
