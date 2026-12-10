import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gilingku/widgets/app_dialog.dart';

void main() {
  testWidgets('Dialog konfirmasi mengembalikan pilihan pengguna', (
    tester,
  ) async {
    var hasil = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                hasil = await showAppConfirmDialog(
                  context,
                  title: 'Hapus Data Petani?',
                  message: 'Data berikut akan dihapus permanen dari daftar.',
                  highlight: 'Pak Slamet',
                  cancelLabel: 'Tidak, Simpan',
                  confirmLabel: 'Ya, Hapus!',
                  destructive: true,
                  emblemAsset: 'assets/images/dialogs/emblem_danger.svg',
                );
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Data Petani?'), findsOneWidget);
    expect(find.text('Pak Slamet'), findsOneWidget);

    await tester.tap(find.text('Ya, Hapus!'));
    await tester.pumpAndSettle();
    expect(hasil, isTrue);
  });

  testWidgets('Flash pop-up menampilkan lambang dan menutup saat diminerti', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppFlashDialog(
                context,
                kind: FlashKind.peringatan,
                title: 'Kadar Air Melebihi 14%',
                message: 'Kadar air tercatat 16,5%.',
                actionLabel: 'Mengerti',
              ),
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Kadar Air Melebihi 14%'), findsOneWidget);

    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('Kadar Air Melebihi 14%'), findsNothing);
  });
}
