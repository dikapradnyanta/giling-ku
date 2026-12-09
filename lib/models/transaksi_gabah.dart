// lib/models/transaksi_gabah.dart
import '../logic/milling_rules.dart';

class TransaksiGabah {
  const TransaksiGabah({
    this.id,
    required this.kode,
    required this.petaniId,
    required this.beratGabah,
    required this.kadarAir,
    required this.metode,
    required this.status,
    required this.tanggal,
    this.petaniNama = '',
    this.petaniSubak = '',
  });

  final int? id;
  final String kode;
  final int petaniId;
  final double beratGabah;
  final double kadarAir;
  final MetodeOngkos metode;
  final StatusTransaksi status;
  final DateTime tanggal;
  final String petaniNama;
  final String petaniSubak;

  double get hasilBeras => MillingRules.hasilBeras(beratGabah);
  double get dedak => MillingRules.dedak(beratGabah);
  double get ongkosUang => MillingRules.ongkosUang(beratGabah);
  double get ongkosNatura => MillingRules.ongkosNatura(hasilBeras);
  double get berasDibawaPetani =>
      MillingRules.berasDibawaPetani(beratGabah, metode);

  TransaksiGabah copyWith({
    int? id,
    String? kode,
    int? petaniId,
    double? beratGabah,
    double? kadarAir,
    MetodeOngkos? metode,
    StatusTransaksi? status,
    DateTime? tanggal,
    String? petaniNama,
    String? petaniSubak,
  }) => TransaksiGabah(
    id: id ?? this.id,
    kode: kode ?? this.kode,
    petaniId: petaniId ?? this.petaniId,
    beratGabah: beratGabah ?? this.beratGabah,
    kadarAir: kadarAir ?? this.kadarAir,
    metode: metode ?? this.metode,
    status: status ?? this.status,
    tanggal: tanggal ?? this.tanggal,
    petaniNama: petaniNama ?? this.petaniNama,
    petaniSubak: petaniSubak ?? this.petaniSubak,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'kode': kode,
    'petani_id': petaniId,
    'berat_gabah': beratGabah,
    'kadar_air': kadarAir,
    'metode': metode.name,
    'status': status.name,
    'tanggal': tanggal.toIso8601String(),
  };

  factory TransaksiGabah.fromMap(Map<String, Object?> map) => TransaksiGabah(
    id: map['id'] as int?,
    kode: map['kode'] as String,
    petaniId: map['petani_id'] as int,
    beratGabah: (map['berat_gabah'] as num).toDouble(),
    kadarAir: (map['kadar_air'] as num).toDouble(),
    metode: MetodeOngkos.values.byName(map['metode'] as String),
    status: StatusTransaksi.values.byName(map['status'] as String),
    tanggal: DateTime.parse(map['tanggal'] as String),
    petaniNama: (map['petani_nama'] as String?) ?? '',
    petaniSubak: (map['petani_subak'] as String?) ?? '',
  );
}
