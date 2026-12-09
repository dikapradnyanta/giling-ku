// lib/models/petani.dart
class Petani {
  const Petani({
    this.id,
    required this.nama,
    required this.subak,
    required this.telepon,
    this.catatan = '',
  });

  final int? id;
  final String nama;
  final String subak;
  final String telepon;
  final String catatan;

  Petani copyWith({
    int? id,
    String? nama,
    String? subak,
    String? telepon,
    String? catatan,
  }) => Petani(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    subak: subak ?? this.subak,
    telepon: telepon ?? this.telepon,
    catatan: catatan ?? this.catatan,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'nama': nama,
    'subak': subak,
    'telepon': telepon,
    'catatan': catatan,
  };

  factory Petani.fromMap(Map<String, Object?> map) => Petani(
    id: map['id'] as int?,
    nama: map['nama'] as String,
    subak: map['subak'] as String,
    telepon: map['telepon'] as String,
    catatan: (map['catatan'] as String?) ?? '',
  );
}
