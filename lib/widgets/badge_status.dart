import 'package:material_ui/material_ui.dart';

import '../models/pesanan.dart';
import '../tema.dart';

class BadgeStatus extends StatelessWidget {
  final StatusPesanan status;

  const BadgeStatus({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Warna.status(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
