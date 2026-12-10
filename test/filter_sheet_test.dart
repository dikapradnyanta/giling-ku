import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gilingku/widgets/filter_sheet.dart';

void main() {
  testWidgets('Pop-up filter mengembalikan status dan kadar air terpilih', (
    tester,
  ) async {
    GabahFilter? hasil;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                hasil = await showFilterGabahSheet(context);
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Gabah'), findsOneWidget);

    await tester.tap(find.text('Basah > 14%'));
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();

    expect(hasil?.kadarAir, 'Basah > 14%');
    expect(hasil?.status, 'Semua');
  });

  testWidgets('Pop-up urutkan mengembalikan opsi yang dipilih', (tester) async {
    UrutanPilihan? hasil;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                hasil = await showUrutkanPetaniSheet(context);
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Urutkan Petani'), findsOneWidget);

    await tester.tap(find.text('Gabah Terbanyak (kg)'));
    await tester.tap(find.text('Terapkan Urutan'));
    await tester.pumpAndSettle();

    expect(hasil?.opsi, UrutkanPetani.gabah);
  });
}
