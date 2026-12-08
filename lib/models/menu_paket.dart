class MenuPaket {
  final int? id;
  final String nama;
  final String isi;
  final int hargaPerPorsi;
  final String? fotoPath;

  const MenuPaket({
    this.id,
    required this.nama,
    required this.isi,
    required this.hargaPerPorsi,
    this.fotoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'isi': isi,
      'harga_per_porsi': hargaPerPorsi,
      'foto_path': fotoPath,
    };
  }

  factory MenuPaket.fromMap(Map<String, dynamic> map) {
    return MenuPaket(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      isi: map['isi'] as String,
      hargaPerPorsi: map['harga_per_porsi'] as int,
      fotoPath: map['foto_path'] as String?,
    );
  }

  /// [tanpaFoto] dipakai untuk menghapus foto (fotoPath menjadi null).
  MenuPaket copyWith({
    int? id,
    String? nama,
    String? isi,
    int? hargaPerPorsi,
    String? fotoPath,
    bool tanpaFoto = false,
  }) {
    return MenuPaket(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      isi: isi ?? this.isi,
      hargaPerPorsi: hargaPerPorsi ?? this.hargaPerPorsi,
      fotoPath: tanpaFoto ? null : (fotoPath ?? this.fotoPath),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MenuPaket &&
        other.id == id &&
        other.nama == nama &&
        other.isi == isi &&
        other.hargaPerPorsi == hargaPerPorsi &&
        other.fotoPath == fotoPath;
  }

  @override
  int get hashCode => Object.hash(id, nama, isi, hargaPerPorsi, fotoPath);
}
