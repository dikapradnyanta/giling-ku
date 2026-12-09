// lib/logic/milling_rules.dart
// Aturan bisnis penggilingan padi. Dart MURNI (tanpa import Flutter) agar mudah diuji.
library;

enum MetodeOngkos { uang, natura }

enum StatusTransaksi { diterima, selesai, ditolak }

/// Konstanta tarif/persentase — ubah di sini saat demo UAS.
class MillingRules {
  MillingRules._();

  /// Batas maksimal kadar air (%) untuk gabah boleh digiling.
  static const double batasKadarAir = 14;

  /// Rendemen beras: 62% dari berat gabah.
  static const double rendemenBeras = 0.62;

  /// Rendemen dedak: 8% dari berat gabah, milik penggilingan.
  static const double rendemenDedak = 0.08;

  /// Tarif ongkos giling (uang): Rp 500 per kg gabah.
  static const double tarifPerKg = 500;

  /// Ongkos giling natura: 10% dari hasil beras.
  static const double tarifNatura = 0.10;

  static double hasilBeras(double beratGabah) => beratGabah * rendemenBeras;

  static double dedak(double beratGabah) => beratGabah * rendemenDedak;

  static double ongkosUang(double beratGabah) => beratGabah * tarifPerKg;

  static double ongkosNatura(double hasilBerasKg) => hasilBerasKg * tarifNatura;

  /// Beras yang dibawa pulang petani.
  static double berasDibawaPetani(double beratGabah, MetodeOngkos metode) {
    final beras = hasilBeras(beratGabah);
    return metode == MetodeOngkos.uang ? beras : beras - ongkosNatura(beras);
  }

  static bool kadarAirBolehGiling(double kadarAir) => kadarAir <= batasKadarAir;

  /// Status transaksi berdasarkan kadar air: di atas batas -> Ditolak.
  /// Gabah yang ditolak tetap disimpan, hanya tidak bisa digiling.
  static StatusTransaksi statusUntukKadarAir(double kadarAir) =>
      kadarAirBolehGiling(kadarAir)
          ? StatusTransaksi.diterima
          : StatusTransaksi.ditolak;

  /// Pesan error kadar air, atau null bila aman digiling.
  static String? pesanKadarAir(double kadarAir) {
    if (kadarAirBolehGiling(kadarAir)) return null;
    return 'Kadar air ${formatAngka(kadarAir)}% di atas batas '
        '${formatAngka(batasKadarAir)}%. Gabah harus dijemur dulu.';
  }

  static String formatAngka(double nilai) {
    final bulat = nilai.round();
    final teks = bulat.toString();
    final sb = StringBuffer();
    for (var i = 0; i < teks.length; i++) {
      if (i > 0 && (teks.length - i) % 3 == 0) sb.write('.');
      sb.write(teks[i]);
    }
    return sb.toString();
  }
}
