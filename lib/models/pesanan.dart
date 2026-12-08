enum StatusPesanan {
  baru('Baru'),
  dikonfirmasi('Dikonfirmasi'),
  dimasak('Dimasak'),
  dikirim('Dikirim'),
  selesai('Selesai');

  final String label;

  const StatusPesanan(this.label);

  static StatusPesanan dariNama(String nama) {
    return StatusPesanan.values.firstWhere(
      (status) => status.name == nama,
      orElse: () => StatusPesanan.baru,
    );
  }
}

class Pesanan {
  final int? id;
  final String namaPemesan;
  final DateTime tanggalAcara;
  final int menuId;
  final int hargaPerPorsi;
  final int jumlahPorsi;
  final double jarakKm;
  final StatusPesanan status;
  final DateTime tanggalDibuat;

  const Pesanan({
    this.id,
    required this.namaPemesan,
    required this.tanggalAcara,
    required this.menuId,
    required this.hargaPerPorsi,
    required this.jumlahPorsi,
    required this.jarakKm,
    this.status = StatusPesanan.baru,
    required this.tanggalDibuat,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama_pemesan': namaPemesan,
      'tanggal_acara': _formatTanggal(tanggalAcara),
      'menu_id': menuId,
      'harga_per_porsi': hargaPerPorsi,
      'jumlah_porsi': jumlahPorsi,
      'jarak_km': jarakKm,
      'status': status.name,
      'tanggal_dibuat': tanggalDibuat.toIso8601String(),
    };
  }

  factory Pesanan.fromMap(Map<String, dynamic> map) {
    return Pesanan(
      id: map['id'] as int?,
      namaPemesan: map['nama_pemesan'] as String,
      tanggalAcara: DateTime.parse(map['tanggal_acara'] as String),
      menuId: map['menu_id'] as int,
      hargaPerPorsi: map['harga_per_porsi'] as int,
      jumlahPorsi: map['jumlah_porsi'] as int,
      jarakKm: (map['jarak_km'] as num).toDouble(),
      status: StatusPesanan.dariNama(map['status'] as String),
      tanggalDibuat: DateTime.parse(map['tanggal_dibuat'] as String),
    );
  }

  Pesanan copyWith({
    int? id,
    String? namaPemesan,
    DateTime? tanggalAcara,
    int? menuId,
    int? hargaPerPorsi,
    int? jumlahPorsi,
    double? jarakKm,
    StatusPesanan? status,
    DateTime? tanggalDibuat,
  }) {
    return Pesanan(
      id: id ?? this.id,
      namaPemesan: namaPemesan ?? this.namaPemesan,
      tanggalAcara: tanggalAcara ?? this.tanggalAcara,
      menuId: menuId ?? this.menuId,
      hargaPerPorsi: hargaPerPorsi ?? this.hargaPerPorsi,
      jumlahPorsi: jumlahPorsi ?? this.jumlahPorsi,
      jarakKm: jarakKm ?? this.jarakKm,
      status: status ?? this.status,
      tanggalDibuat: tanggalDibuat ?? this.tanggalDibuat,
    );
  }

  /// Format yyyy-MM-dd, hanya tanggal tanpa jam.
  static String _formatTanggal(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan-$hari';
  }

  @override
  bool operator ==(Object other) {
    return other is Pesanan &&
        other.id == id &&
        other.namaPemesan == namaPemesan &&
        other.tanggalAcara == tanggalAcara &&
        other.menuId == menuId &&
        other.hargaPerPorsi == hargaPerPorsi &&
        other.jumlahPorsi == jumlahPorsi &&
        other.jarakKm == jarakKm &&
        other.status == status &&
        other.tanggalDibuat == tanggalDibuat;
  }

  @override
  int get hashCode => Object.hash(
        id,
        namaPemesan,
        tanggalAcara,
        menuId,
        hargaPerPorsi,
        jumlahPorsi,
        jarakKm,
        status,
        tanggalDibuat,
      );
}
