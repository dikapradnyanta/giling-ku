import 'package:flutter_test/flutter_test.dart';
import 'package:gilingku/logic/milling_rules.dart';

void main() {
  group('Hitungan hasil giling', () {
    test('gabah 1.000 kg menghasilkan beras 620 kg dan dedak 80 kg', () {
      expect(MillingRules.hasilBeras(1000), 620);
      expect(MillingRules.dedak(1000), 80);
    });
  });

  group('Ongkos giling', () {
    test('bayar uang: ongkos Rp500.000, petani bawa pulang 620 kg beras', () {
      expect(MillingRules.ongkosUang(1000), 500000);
      expect(MillingRules.berasDibawaPetani(1000, MetodeOngkos.uang), 620);
    });

    test(
      'bayar natura: 62 kg beras untuk penggilingan, petani bawa pulang 558 kg',
      () {
        expect(MillingRules.ongkosNatura(620), 62);
        expect(MillingRules.berasDibawaPetani(1000, MetodeOngkos.natura), 558);
      },
    );
  });

  group('Batas kadar air', () {
    test('kadar air 16% ditolak dengan pesan jelas', () {
      expect(MillingRules.kadarAirBolehGiling(16), isFalse);
      expect(
        MillingRules.pesanKadarAir(16),
        'Kadar air 16% di atas batas 14%. Gabah harus dijemur dulu.',
      );
    });

    test('kadar air 14% diterima, 14,1% ditolak', () {
      expect(MillingRules.kadarAirBolehGiling(14), isTrue);
      expect(MillingRules.pesanKadarAir(14), isNull);
      expect(MillingRules.kadarAirBolehGiling(14.1), isFalse);
    });

    test('gabah di atas batas kadar air tetap disimpan dengan status ditolak', () {
      expect(
        MillingRules.statusUntukKadarAir(16),
        StatusTransaksi.ditolak,
      );
      expect(
        MillingRules.statusUntukKadarAir(13),
        StatusTransaksi.diterima,
      );
    });
  });

  test('formatAngka memakai pemisah ribuan gaya Indonesia', () {
    expect(MillingRules.formatAngka(1000), '1.000');
    expect(MillingRules.formatAngka(500000), '500.000');
    expect(MillingRules.formatAngka(14), '14');
  });
}
